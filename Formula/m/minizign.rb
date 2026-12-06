class Minizign < Formula
  desc "Minisign reimplemented in Zig"
  homepage "https://github.com/jedisct1/zig-minisign"
  url "https://github.com/jedisct1/zig-minisign/archive/refs/tags/0.2.1.tar.gz"
  sha256 "f61925b1510856243e4b16715892bd00152c5f9a1e55de0000a8c816b914b9b3"
  license "ISC"
  head "https://github.com/jedisct1/zig-minisign.git", branch: "main"

  bottle do
    manifest_sha256 "7ebb8ddd1d4343fc82a7be8d3a062f77c4edbbd92f0697f791a9aa68d759d26c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "88c0cf6ee25f73ea5c56b27e72b86dd81e512a5d87d251be3452a85a0d89b159"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "38e06ff7c552f2daa29159650f15415865f0de520c8d23567bbcb3eee1a3a56e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0948a0117d7b360feab794b1a7ae8fe2a767801fbcfad6b7b241a3fa251afd91"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ff1a1c69a91a00fe493ac8d648ef39ffd5c1e94694f5dd1214f425b29bb3d2a7"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "e0c38ea2740709993771931e9ec40347a3620a9bfcb8242c10de973a24e21439"
  end

  depends_on "zig" => :build

  deny_network_access!

  def fetch
    system "zig", "build", "--fetch=all"
  end

  def install
    system "zig", "build", *std_zig_args
  end

  test do
    # Generate a test key pair with an empty password
    pipe_output("#{bin}/minizign -G -s #{testpath}/test.key -p #{testpath}/test.pub", "\n", 0)
    assert_path_exists testpath/"test.key"
    assert_path_exists testpath/"test.pub"

    # Create a test file and sign it
    (testpath/"test.txt").write "Out of the mountain of despair, a stone of hope."
    system bin/"minizign", "-S", "-s", "test.key", "-m", "test.txt"
    assert_path_exists testpath/"test.txt.minisig2"

    # Verify the signature
    system bin/"minizign", "-V", "-p", "test.pub", "-m", "test.txt"
  end
end
