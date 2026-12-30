class Bkcrack < Formula
  desc "Crack legacy zip encryption with Biham and Kocher's known plaintext attack"
  homepage "https://github.com/kimci86/bkcrack"
  url "https://github.com/kimci86/bkcrack/archive/refs/tags/v1.8.3.tar.gz"
  sha256 "f43f6f85a79b5f450970084d3bcaf45ee3bebd092c86ae54f2f8c00692b88cbe"
  license "Zlib"
  head "https://github.com/kimci86/bkcrack.git", branch: "master"

  bottle do
    manifest_sha256 "f33afefaddb97b0e4b40c6f34e86ba097a11bba43736cb676b1e8ee46d1f73c5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "55d36d347fc9a3386beb97224eeeb00fb5a3b45b1ab65bf25575d567d2ece46d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f0f204ab7d484eb75b8a72cca987773be232f226e885c350a87a6953f9696948"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "30612cc76e30a8713b3f857973659e504a05793a37fbe3ec0c2eb0b20a36627f"
    sha256 cellar: :any,                 arm64_linux:       "98b35ca1b6412904a97e0e39d6b4be2321cd968d831b7ef5f21a10cb7dc5c00d"
    sha256 cellar: :any,                 x86_64_linux:      "4ad92f1c6f65065d1ee25b71d01b479639a2de008c95f9dabb26dad1212c66f6"
  end

  depends_on "cmake" => :build

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", *std_cmake_args
    system "cmake", "--build", "build"
    bin.install "build/src/cli/bkcrack"
    pkgshare.install "example"
  end

  test do
    output = shell_output("#{bin}/bkcrack -L #{pkgshare}/example/secrets.zip")
    assert_match "advice.jpg", output
    assert_match "spiral.svg", output

    assert_match version.to_s, shell_output("#{bin}/bkcrack --help")
  end
end
