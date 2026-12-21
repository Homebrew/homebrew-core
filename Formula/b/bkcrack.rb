class Bkcrack < Formula
  desc "Crack legacy zip encryption with Biham and Kocher's known plaintext attack"
  homepage "https://github.com/kimci86/bkcrack"
  url "https://github.com/kimci86/bkcrack/archive/refs/tags/v1.8.2.tar.gz"
  sha256 "1fc10f3795c5728172d2a9e5b1a77d6b109e7160ec57210951325d0433a6878f"
  license "Zlib"
  head "https://github.com/kimci86/bkcrack.git", branch: "master"

  bottle do
    manifest_sha256 "6df35898dd09acaac16c76b7fd7ca219795dfd2ca2baf1e3428db9ab6b25f0c1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7616c0e335cba1fbe6a14e8fd4be43837bb444fa936470a4a3f181ccb9d1b8a8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "92d0971e3089965e24069a9e1348141a3b4092155bd34e5e6bcd439168d3a005"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "33914655bf14f8f1f6d40a6818c407ec37c2ab41be11b862fa368fd0e480c2dc"
    sha256 cellar: :any,                 arm64_linux:       "168a5ad4272b19a9d45b3fa94a523821a54db3c679badd1658a17b82b6a69725"
    sha256 cellar: :any,                 x86_64_linux:      "10d072bb4ded0128eb1d97245c7cf22f382cb2689baf752dbe4f772a48dcf6ce"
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
