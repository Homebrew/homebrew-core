class Tarantool < Formula
  desc "In-memory database and Lua application server"
  homepage "https://tarantool.org/"
  url "https://hb.bizmrg.com/tarantool_repo/sources/tarantool-3.10.0.tar.gz"
  sha256 "64fd4dc2289f56cc9176d88495798d6c408b3dc657f107518cbc6d3b09331f2a"
  license "BSD-2-Clause"
  revision 1
  version_scheme 1
  head "https://github.com/tarantool/tarantool.git", branch: "master"

  # The upstream release page (https://www.tarantool.io/en/doc/latest/release/)
  # simply links to GitHub releases, so we check the "latest" release directly.
  livecheck do
    url :head
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "0e5d81a1f48f6eaa1dc293c2962dac83495d6d2eb1c2c318fda16f5f5dc947f5"
    sha256 cellar: :any, arm64_golden_gate: "0407b6ee7e1034aaec0b930bac114cad41c679681c83b5540fa3db6b6b2f43a4"
    sha256 cellar: :any, arm64_tahoe:       "ccd4f97e5c56f531b0a44454b04cbda724418fc9512d76c9cd638e151c8f2167"
    sha256 cellar: :any, arm64_sequoia:     "d3568b04b78943ec0fb9e171dfbfecffb446f0f4e64be24b538a7ccbda5282f1"
    sha256 cellar: :any, arm64_linux:       "9f5a7d51cf98822ebeaa2d28a65b23e4a168ff7be7431f3032e818a465f70a41"
    sha256 cellar: :any, x86_64_linux:      "b71543a066728807da5487acd4d1290f48bceddba85ebf4f1f0fb8407718295c"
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
