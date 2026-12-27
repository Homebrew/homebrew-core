class SagittariusScheme < Formula
  desc "Free Scheme implementation supporting R6RS and R7RS"
  homepage "https://github.com/ktakashi/sagittarius-scheme"
  url "https://github.com/ktakashi/sagittarius-scheme/releases/download/v0.9.16/sagittarius-0.9.16.tar.gz"
  sha256 "8c434ae522bf36446b263a6c3020264df3cfe0a1cdea4301d8268e00d4202fa1"
  license "BSD-2-Clause"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "2bf373e87947c68e11d76bf66d64473a3697915754119bcf54f5370815516c8b"
    sha256 cellar: :any, arm64_golden_gate: "156ff132ec3c4affba29f402d75979a06a7c9113cc323b0d676581297a4201ed"
    sha256 cellar: :any, arm64_tahoe:       "a1e78190d3b248eae9256cdd7b64125907df34a669cb886fb3be3770ffb0d37e"
    sha256 cellar: :any, arm64_sequoia:     "446c5fcfb697e1e33b7406e7d207eb8c55b27bb2f16d0534564a7c3982d31a11"
    sha256 cellar: :any, arm64_linux:       "84c0388e32b1970868f36e8682546c5ae62191e912a1242156f4a56839508378"
    sha256 cellar: :any, x86_64_linux:      "9594793f0e763006e1492bc74e79dc4027a0608c2282404df4c963e592029e94"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "bdw-gc"
  depends_on "openssl@4"
  depends_on "unixodbc"

  uses_from_macos "libffi"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    # Work around build error on Apple Silicon by forcing little endian.
    # src/sagittarius/private/sagittariusdefs.h:200:3: error: Failed to detect endian
    ENV.append_to_cflags "-D_LITTLE_ENDIAN" if OS.mac? && Hardware::CPU.arm?

    system "cmake", "-S", ".", "-B", "build", "-DODBC_LIBRARIES=odbc", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    assert_equal "4", shell_output("#{bin}/sagittarius -e '(display (+ 1 3))(exit)'")
  end
end
