#!/usr/bin/env python3
"""Finalize a Godot 4.6.x Android export for the RP Duo Lite port.

Steps:
 1. Read assets/assets.sparsepck (Godot "sparse bundle" v3 pack directory).
 2. De-duplicate directory entries by path (keep the LAST record for each path).
    Godot 4.6.1 writes some scripts twice, with a stale/larger size+md5 on the
    first record; PackedData::add_path keeps the first record, which truncates or
    corrupts those scripts on device. Deduplicating keeps the correct record.
 3. Re-pack the APK: drop META-INF, store every assets/ entry uncompressed
    (STORED) so Godot/AAsset reads them directly from the APK.
 4. zipalign + apksigner (v2/v3).

usage: finalize_apk.py <exported.apk> <out-prefix>   -> <out-prefix>-signed.apk

Required environment variables (never hard-code signing secrets):
  SMB1R_KEYSTORE            path to the release keystore (.keystore/.jks)
  SMB1R_KEYSTORE_PASSWORD   keystore/key password

Optional environment variables:
  SMB1R_KEY_ALIAS           key alias (default: smb1r)
  ANDROID_HOME / ANDROID_SDK_ROOT
                            Android SDK root (used to find build-tools)
  ANDROID_BUILD_TOOLS       explicit build-tools directory (overrides SDK lookup)
  JAVA_HOME                 JDK directory; its bin folder is added to PATH
"""
import glob
import os
import struct
import subprocess
import sys
import zipfile


def _version_key(path: str):
    parts = []
    for piece in os.path.basename(path).split("."):
        parts.append(int(piece) if piece.isdigit() else 0)
    return parts


def find_build_tools() -> str:
    explicit = os.environ.get("ANDROID_BUILD_TOOLS", "").strip()
    if explicit:
        if os.path.isdir(explicit):
            return explicit
        raise SystemExit(f"ANDROID_BUILD_TOOLS does not exist: {explicit}")

    sdk = os.environ.get("ANDROID_HOME") or os.environ.get("ANDROID_SDK_ROOT")
    if not sdk:
        raise SystemExit("Set ANDROID_HOME (or ANDROID_SDK_ROOT) to your Android SDK directory.")
    root = os.path.join(sdk, "build-tools")
    candidates = [d for d in glob.glob(os.path.join(root, "*")) if os.path.isdir(d)]
    if not candidates:
        raise SystemExit(f"No Android build-tools found under: {root}")
    return max(candidates, key=_version_key)


def build_tool(bt: str, name: str) -> str:
    if os.name == "nt":
        for suffix in (".exe", ".bat", ".cmd"):
            candidate = os.path.join(bt, name + suffix)
            if os.path.exists(candidate):
                return candidate
        return os.path.join(bt, name + ".exe")
    return os.path.join(bt, name)


def run_tool(cmd, env=None):
    if os.name == "nt" and cmd[0].lower().endswith((".bat", ".cmd")):
        cmd = [os.environ.get("COMSPEC", "cmd.exe"), "/c"] + cmd
    subprocess.run(cmd, check=True, env=env)


def parse_pck(sp: bytes):
    file_base, dir_off = struct.unpack_from("<QQ", sp, 24)
    p = dir_off
    cnt = struct.unpack_from("<I", sp, p)[0]
    p += 4
    ents = []
    for _ in range(cnt):
        start = p
        sl = struct.unpack_from("<I", sp, p)[0]
        p += 4
        raw = sp[p:p + sl]
        p += sl
        ofs, size = struct.unpack_from("<QQ", sp, p)
        p += 32
        fl = struct.unpack_from("<I", sp, p)[0]
        p += 4
        key = raw.rstrip(b"\x00").decode("utf-8")
        ents.append({"key": key, "rec": sp[start:p], "size": size})
    return file_base, dir_off, sp[:dir_off], ents


def dedup_keep_last(ents):
    last = {}
    for i, e in enumerate(ents):
        last[e["key"]] = i
    out = [e for i, e in enumerate(ents) if last[e["key"]] == i]
    return out


def build_pck(hdr: bytes, ents):
    out = bytearray(hdr)
    out += struct.pack("<I", len(ents))
    for e in ents:
        out += e["rec"]
    return bytes(out)


def main():
    if len(sys.argv) != 3:
        raise SystemExit("usage: finalize_apk.py <exported.apk> <out-prefix>")

    ks = os.environ.get("SMB1R_KEYSTORE", "").strip()
    if not ks or not os.path.isfile(ks):
        raise SystemExit("Set SMB1R_KEYSTORE to an existing release keystore file.")
    if not os.environ.get("SMB1R_KEYSTORE_PASSWORD"):
        raise SystemExit("Set SMB1R_KEYSTORE_PASSWORD to the keystore/key password.")
    key_alias = os.environ.get("SMB1R_KEY_ALIAS", "smb1r").strip() or "smb1r"

    bt = find_build_tools()
    zipalign = build_tool(bt, "zipalign")
    apksigner = build_tool(bt, "apksigner")
    if not os.path.exists(zipalign):
        raise SystemExit(f"zipalign not found: {zipalign}")
    if not os.path.exists(apksigner):
        raise SystemExit(f"apksigner not found: {apksigner}")

    src, outp = sys.argv[1], sys.argv[2]
    raw, al, signed = outp + "-raw.apk", outp + "-al.apk", outp + "-signed.apk"

    zin = zipfile.ZipFile(src)
    repl = {}
    if "assets/assets.sparsepck" in zin.namelist():
        sp = zin.read("assets/assets.sparsepck")
        fb, dOff, hdr, ents = parse_pck(sp)
        ded = dedup_keep_last(ents)
        print(f"sparsepck entries: {len(ents)} -> {len(ded)} (removed {len(ents) - len(ded)} duplicates)")
        if len(ded) != len(ents):
            repl["assets/assets.sparsepck"] = build_pck(hdr, ded)
            print(f"sparsepck size: {len(sp)} -> {len(repl['assets/assets.sparsepck'])}")

    zout = zipfile.ZipFile(raw, "w")
    for i in zin.infolist():
        if i.filename.startswith("META-INF/"):
            continue
        data = repl.get(i.filename, zin.read(i.filename))
        ct = i.compress_type
        if i.filename.startswith("assets/"):
            ct = zipfile.ZIP_STORED
        zi = zipfile.ZipInfo(i.filename, date_time=i.date_time)
        zi.compress_type = ct
        zi.external_attr = i.external_attr
        zout.writestr(zi, data, compress_type=ct, compresslevel=None if ct == 0 else 9)
    zout.close()
    zin.close()

    run_tool([zipalign, "-f", "-p", "4", raw, al])

    env = dict(os.environ)
    java_home = env.get("JAVA_HOME", "").strip()
    if java_home:
        env["PATH"] = os.path.join(java_home, "bin") + os.pathsep + env.get("PATH", "")

    # Pass secrets via apksigner's "env:" syntax so they do not appear in process listings.
    run_tool(
        [
            apksigner,
            "sign",
            "--ks", ks,
            "--ks-key-alias", key_alias,
            "--ks-pass", "env:SMB1R_KEYSTORE_PASSWORD",
            "--key-pass", "env:SMB1R_KEYSTORE_PASSWORD",
            "--v1-signing-enabled", "false",
            "--v2-signing-enabled", "true",
            "--v3-signing-enabled", "true",
            "--out", signed,
            al,
        ],
        env=env,
    )
    print("SIGNED", signed, os.path.getsize(signed))


if __name__ == "__main__":
    main()