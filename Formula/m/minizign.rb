class Minizign < Formula
  desc "Minisign reimplemented in Zig"
  homepage "https://github.com/jedisct1/zig-minisign"
  url "https://github.com/jedisct1/zig-minisign/archive/refs/tags/0.2.0.tar.gz"
  sha256 "beb5b4239c209bbe7634e0d2be2ed3d381751187b6f92176763d64444064fb68"
  license "ISC"
  head "https://github.com/jedisct1/zig-minisign.git", branch: "main"

  bottle do
    manifest_sha256 "97cca2752b573ff2955d2c9fc2c53047b2e19fe5e8ebd203b9e9acc1a1c05ff2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "75f1bbea92805515b49dbe57ee1e63a8eb82eebcbde8fedbd48d9d308e4d0731"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2d4c9c64b58e833a8e8beb592199864aab4aba8c5484fd0496790c3295c2a26a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "14297d676d0c9846cf12928f290581850e459a189626171bf15ddc64b63d6e44"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "627f42dda8cf22fc9afd5a678c465c2dda98074d4ccd21c9ff93838e2abdffd9"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "712fd6cc313ee2dee8b4ab4afc80fa99522fc5f1417f1f41b5ad8ba17b08d137"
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
