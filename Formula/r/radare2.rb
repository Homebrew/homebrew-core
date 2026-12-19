class Radare2 < Formula
  desc "Reverse engineering framework"
  homepage "https://radare.org"
  license "LGPL-3.0-only"
  head "https://github.com/radareorg/radare2.git", branch: "master"

  stable do
    url "https://github.com/radareorg/radare2/archive/refs/tags/6.2.6.tar.gz"
    sha256 "ef5ae9a0785be28ff38ea61e3b1351232c068691868bab98613c67a8b7aa4872"

    resource "qjs" do
      url "https://github.com/quickjs-ng/quickjs/archive/b51e5278439b2fa0510fbb1f3b3dff9f0064d5d7.tar.gz"
      version "b51e5278439b2fa0510fbb1f3b3dff9f0064d5d7"
      sha256 "34e92aefe62e06638c72fe9d13e6f0c1cf445744aa0068f7fd29afba4d31fdf9"

      livecheck do
        url "https://raw.githubusercontent.com/radareorg/radare2/refs/tags/#{LATEST_VERSION}/subprojects/qjs.wrap"
        regex(/^revision = (\h+)$/i)
      end
    end

    resource "sdb" do
      url "https://github.com/radareorg/sdb/archive/refs/tags/2.6.2.tar.gz"
      sha256 "ca634db0bc0f85f1e65b05c576b791905422426df0f0a6d99cd4d0e1a40b1e8a"

      livecheck do
        url "https://raw.githubusercontent.com/radareorg/radare2/refs/tags/#{LATEST_VERSION}/subprojects/sdb.wrap"
        regex(/^revision = v?(\d+(?:\.\d+)+)$/i)
      end
    end
  end

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    rebuild 1
    manifest_sha256 "e6efbfb856ca2ca40b41fc5cf255822fe6fa420a92aecb969e4bf1440f85ff7e"
    sha256 arm64_golden_gate: "cfe3ed68c29dbbb2f3bd9ea0e9c163e87fa565a42628db4bfcb0c55f5d9b6c84"
    sha256 arm64_tahoe:       "54d0eac9d75d02dbc2fac7c004368629b1826c5a6f7018e79439d1e60f358716"
    sha256 arm64_sequoia:     "de9cb53ce225038ffee63bf64e4ba2860e907faa339de8ab743492d4c2b71268"
    sha256 arm64_linux:       "6bff0f82b3d3f6dada726ec177d2cd43163fcffa08b7bec9c17e23bc154c946a"
    sha256 x86_64_linux:      "e0cb2fb1feaf43430299acd74c2e53d0bf010b30a9c869dfd80a32d24f013663"
  end

  depends_on "meson" => :build
  depends_on "ninja" => :build
  depends_on "capstone"
  depends_on "libmagic"
  depends_on "libzip"
  depends_on "lz4"
  depends_on "pkgconf" => :no_linkage # Required for r2pm (https://github.com/radareorg/radare2-pm/issues/170)
  depends_on "xxhash"
  depends_on "zydis"

  uses_from_macos "python" => :build

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    return unless build.head?

    # Allow HEAD to download the versions of subprojects it needs
    system "meson", "subprojects", "download", "sdb", "qjs"
  end

  def install
    resources.each { |r| r.stage("subprojects/packagecache/#{r.name}") } if build.stable?
    ENV.append "LDFLAGS", "-Wl,-rpath,#{rpath}" if OS.mac?

    args = %w[
      -Denable_tests=false
      -Duse_sys_capstone=true
      -Duse_sys_lz4=true
      -Duse_sys_magic=true
      -Duse_sys_xxhash=true
      -Duse_sys_zip=true
      -Duse_sys_zlib=true
      -Duse_sys_zydis=true
    ]
    system "meson", "setup", "build", *args, *std_meson_args
    system "meson", "compile", "-C", "build", "--verbose"
    system "meson", "install", "-C", "build"
  end

  test do
    assert_match "radare2 #{version}", shell_output("#{bin}/r2 -v")
  end
end
