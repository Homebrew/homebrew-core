class Watchman < Formula
  include Language::Python::Shebang

  desc "Watch files and take action when they change"
  homepage "https://meta.github.io/watchman/"
  url "https://github.com/meta/watchman/archive/refs/tags/v2026.11.30.00.tar.gz"
  sha256 "d0be46e5ee247dffe69422cfa39dc0dd02302d99c0fcde844b5568886adfcf2e"
  license "MIT"
  head "https://github.com/meta/watchman.git", branch: "main"

  bottle do
    manifest_sha256 "9cb779ba663ee96cc31792233d2bee1cae3903dc9bf25196bbc9a1374e558011"
    sha256 cellar: :any, arm64_golden_gate: "11d77f1031f522f5b58a168d3ae8fd7260f9e1283c8114c6cbca8b5ad836cd2d"
    sha256 cellar: :any, arm64_tahoe:       "5b975fb6a9ae19c21d391225206843d5f863318a8a363a091e2c13b650d2534f"
    sha256 cellar: :any, arm64_sequoia:     "c9de27f2429e87009e3d202ae83b067d0573ca36085c23f976c6e78604af32da"
    sha256 cellar: :any, arm64_linux:       "7e79f2f843b648cca19bb6e13d945f00d448776bf1af0c78c0db838b27bb7e84"
    sha256 cellar: :any, x86_64_linux:      "816ce7a0903319dc222c6fc735813d3c9c3caa1d953712243400c6d33bd5fa49"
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
