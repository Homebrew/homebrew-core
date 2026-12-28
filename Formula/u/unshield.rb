class Unshield < Formula
  desc "Extract files from InstallShield cabinet files"
  homepage "https://github.com/twogood/unshield"
  url "https://github.com/twogood/unshield/archive/refs/tags/1.7.0.tar.gz"
  sha256 "50add1dd2a8889ff14fd56c2669e3ae3c7e51a10be64dfd086f375eae20600d2"
  license "MIT"
  head "https://github.com/twogood/unshield.git", branch: "main"

  bottle do
    manifest_sha256 "e23d91343a5509beac905685faa6f687268157fa6f73ffd11485155f44cdfdf6"
    sha256 cellar: :any, arm64_golden_gate: "c7a94bbfcf55967d0ad8e8d3b8aaab245fb42e0b17fe2d287e727116880f3d32"
    sha256 cellar: :any, arm64_tahoe:       "935f69c499496806541d513c2e43050c4703669f9c1e58426c42c05cf54f767d"
    sha256 cellar: :any, arm64_sequoia:     "6af883eeb95ad7dedbb0eda2af35303725fbfc2ed0a050756b2af4479a209d74"
    sha256 cellar: :any, arm64_linux:       "984fbea250478f6c5a2664a3ee533b4b86f2cbebb2b6d4726626aa5a2d989d41"
    sha256 cellar: :any, x86_64_linux:      "b159e3a3f91dbd98ecfff300b2ea725bf16729027a2005894f5742bba0e43f27"
  end

  depends_on "cmake" => :build
  depends_on "openssl@4"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    # cmake check for libiconv will miss the OS library without this hint
    ENV.append "LDFLAGS", "-liconv" if OS.mac?

    system "cmake", "-S", ".", "-B", "build", "-DUSE_OUR_OWN_MD5=OFF", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    system bin/"unshield", "-e", "sjis", "-V"
  end
end
