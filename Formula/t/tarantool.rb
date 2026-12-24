class Tarantool < Formula
  desc "In-memory database and Lua application server"
  homepage "https://tarantool.org/"
  url "https://hb.bizmrg.com/tarantool_repo/sources/tarantool-3.10.0.tar.gz"
  sha256 "64fd4dc2289f56cc9176d88495798d6c408b3dc657f107518cbc6d3b09331f2a"
  license "BSD-2-Clause"
  version_scheme 1
  head "https://github.com/tarantool/tarantool.git", branch: "master"

  # The upstream release page (https://www.tarantool.io/en/doc/latest/release/)
  # simply links to GitHub releases, so we check the "latest" release directly.
  livecheck do
    url :head
    strategy :github_latest
  end

  bottle do
    rebuild 1
    manifest_sha256 "cfa55a24028fd2c5604d4d44be11e144e60b80dcf2d44ff525166b7f0ce39fd5"
    sha256 cellar: :any, arm64_golden_gate: "7143c4768e56c2684c4b411e95275f1219c9a36591eabb90b463f36423ddcb30"
    sha256 cellar: :any, arm64_tahoe:       "8f421865e0b33270bb256237588ad2e613534d1dbe68c3c36aaf37db52264707"
    sha256 cellar: :any, arm64_sequoia:     "fff57df07b6e55a996dff5a1f326241811f1f8ffd84ac654cc02c51c67d14c9d"
    sha256 cellar: :any, arm64_linux:       "31fbb64a25d6fdfc7cb910d64dcb9815760511e4d10204f1c1b17db3cbfcf7c6"
    sha256 cellar: :any, x86_64_linux:      "1fa0f9ddb73432aff8ea63b08767b0bcddc772b3e30368be70804b2a52b46f19"
  end

  depends_on "cmake" => :build
  depends_on "icu4c@79"
  depends_on "libyaml"
  depends_on "openssl@4"
  depends_on "readline"
  depends_on "zstd"

  uses_from_macos "curl", since: :sonoma # curl 8.4.0+
  uses_from_macos "ncurses"

  on_linux do
    depends_on "libunwind"
  end

  deny_network_access!

  def install
    icu4c_prefix = dep("icu4c").opt_prefix
    openssl_prefix = dep("openssl").opt_prefix
    args = %W[
      -DCMAKE_INSTALL_SYSCONFDIR=#{etc}
      -DCMAKE_INSTALL_LOCALSTATEDIR=#{var}
      -DENABLE_DIST=ON
      -DICU_ROOT=#{icu4c_prefix}
      -DOPENSSL_ROOT_DIR=#{openssl_prefix}
      -DREADLINE_ROOT=#{formula_opt_prefix("readline")}
      -DENABLE_BUNDLED_LIBCURL=OFF
      -DENABLE_BUNDLED_LIBUNWIND=OFF
      -DENABLE_BUNDLED_LIBYAML=OFF
      -DENABLE_BUNDLED_MIMALLOC=OFF
      -DENABLE_BUNDLED_ZSTD=OFF
      -DLUAJIT_NO_UNWIND=ON
    ]
    if OS.mac?
      sdk_path = MacOS.sdk_for_formula(self).path
      args << "-DCURL_ROOT_DIR=#{sdk_path}/usr"
    end

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    (var/"lib/tarantool").mkpath
    (var/"log/tarantool").mkpath
    (var/"run/tarantool").mkpath
  end

  test do
    (testpath/"test.lua").write <<~LUA
      box.cfg{}
      local s = box.schema.create_space("test")
      s:create_index("primary")
      local tup = {1, 2, 3, 4}
      s:insert(tup)
      local ret = s:get(tup[1])
      if (ret[3] ~= tup[3]) then
        os.exit(-1)
      end
      os.exit(0)
    LUA
    system bin/"tarantool", testpath/"test.lua"
  end
end
