class Watchman < Formula
  include Language::Python::Shebang

  desc "Watch files and take action when they change"
  homepage "https://meta.github.io/watchman/"
  url "https://github.com/meta/watchman/archive/refs/tags/v2026.12.07.00.tar.gz"
  sha256 "db054110dfc52bad70f80dd4f34189d4492666be6a34316658f28002b94fa31d"
  license "MIT"
  head "https://github.com/meta/watchman.git", branch: "main"

  bottle do
    manifest_sha256 "b483102370d5e481ec29649aeb19a7f316b5de499ce044361ed517e2d60d0766"
    sha256 cellar: :any, arm64_golden_gate: "7f614106e56fe0e5d7f9ed18bbf9653a64230f7a7ab52db8b4e5900e7ac84689"
    sha256 cellar: :any, arm64_tahoe:       "4957542b74100cbceb03ef2770635824b763a9933a88bdfc5129e9636b233b7d"
    sha256 cellar: :any, arm64_sequoia:     "f4cf67ee94276b271797cb41d64c2648fd98b5cd2f43ca19d667470fe666191b"
    sha256 cellar: :any, arm64_linux:       "8ef27640e7ce22a878c928e37a3954eab0fa3b33ab0cf66b670b08589e8c0be6"
    sha256 cellar: :any, x86_64_linux:      "547cbc79e08b0cd1b11c93855da568bdf0e102aff7b3469ecb6f99aa6fc0cba2"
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
