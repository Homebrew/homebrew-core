class Watchman < Formula
  include Language::Python::Shebang

  desc "Watch files and take action when they change"
  homepage "https://meta.github.io/watchman/"
  url "https://github.com/meta/watchman/archive/refs/tags/v2026.12.14.00.tar.gz"
  sha256 "87862fcbfaa9d6861d9b9be59db95ed39425e35c3be718fdbee9864eda19c585"
  license "MIT"
  revision 1
  head "https://github.com/meta/watchman.git", branch: "main"

  bottle do
    manifest_sha256 "f317b01f39426ae79cbbb4bdd40332740be3a08fc74b1fc87a63781693300c5a"
    sha256 cellar: :any, arm64_golden_gate: "6422010e4455ceb1bfeb1bea11e7570ccc1049f965f90f5283699f595b5f23df"
    sha256 cellar: :any, arm64_tahoe:       "13da1bc50dbcab4a9c0f661e20b3ad7e315b688f6143604d28533795af6ecae4"
    sha256 cellar: :any, arm64_sequoia:     "0e98369bd9a40eeb1ad2e1f6969f1fcf639ad5f3b00f484226ac4b6042b01775"
    sha256 cellar: :any, arm64_linux:       "70e164d5b8b478e1c20dac5c8bc768da75b75566d6cce1efef9063a72807b0c1"
    sha256 cellar: :any, x86_64_linux:      "f9eedfcee85ccc4931a5ec0f96aa2587e646156207ab9594eba01e3a3c61328b"
  end

  depends_on "cmake" => :build
  depends_on "cpptoml" => :build
  depends_on "gflags" => :build
  depends_on "googletest" => :build
  depends_on "libevent" => :build
  depends_on "mvfst" => :build
  depends_on "openssl@4" => :build
  depends_on "pkgconf" => :build
  depends_on "python-setuptools" => :build
  depends_on "rust" => :build
  depends_on "edencommon"
  depends_on "fb303"
  depends_on "fbthrift"
  depends_on "fmt"
  depends_on "folly"
  depends_on "glog"
  depends_on "pcre2"
  depends_on "python@3.15"

  on_linux do
    depends_on "libunwind"
    depends_on "openssl@4"
  end

  deny_network_access!

  def fetch
    system "cargo", "vendor", "--manifest-path", "watchman/cli/Cargo.toml"
  end

  def install
    ENV["RUST_VENDORED_CRATES_DIR"] = buildpath/"vendor"

    # Match the F14 ABI in bottled Folly instead of compiling for the host CPU.
    if OS.linux? && Tab.for_formula(Formula["folly"]).built_as_bottle
      ENV["HOMEBREW_OPTFLAGS"] = Hardware::CPU.optimization_flags.fetch(Hardware.oldest_cpu)
    end

    # NOTE: Setting `BUILD_SHARED_LIBS=ON` will generate DSOs for Eden libraries.
    #       These libraries are not part of any install targets and have the wrong
    #       RPATHs configured, so will need to be installed and relocated manually
    #       if they are built as shared libraries. They're not used by any other
    #       formulae, so let's link them statically instead. This is done by default.
    build_user = tap&.user || "Homebrew"
    openssl_prefix = dep("openssl").opt_prefix
    args = %W[
      -DENABLE_EDEN_SUPPORT=ON
      -DPython3_EXECUTABLE=#{python3}
      -DWATCHMAN_VERSION_OVERRIDE=#{version}
      -DWATCHMAN_BUILDINFO_OVERRIDE=#{build_user}
      -DWATCHMAN_USE_XDG_STATE_HOME=ON
      -DCMAKE_CXX_STANDARD=20
      -DOPENSSL_ROOT_DIR=#{openssl_prefix}
    ]
    # Avoid overlinking with libsodium and mvfst
    args << "-DCMAKE_EXE_LINKER_FLAGS=-Wl,-dead_strip_dylibs" if OS.mac?

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    path = Pathname.new(File.join(prefix, HOMEBREW_PREFIX))
    bin.install (path/"bin").children
    lib.install (path/"lib").children
    rm_r(path)

    rewrite_shebang detected_python_shebang, *bin.children
  end

  test do
    assert_equal(version.to_s, shell_output("#{bin}/watchman -v").chomp)
  end
end
