class Mddog < Formula
  desc "GitHub-style terminal Markdown viewer with big headings, diagrams, and math"
  homepage "https://github.com/qu8n/mddog"
  url "https://github.com/qu8n/mddog/archive/refs/tags/v2.1.0.tar.gz"
  sha256 "1f5eba3d6bd12ab0132950ea097fa557f1b135d6bcb5f1c6365188f99c7a41d8"
  license "MIT"
  head "https://github.com/qu8n/mddog.git", branch: "main"

  bottle do
    manifest_sha256 "78bf63e7ab20eee83cb4e49709301f934b748d9b42bbdaad2533b1ad4897f1dd"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3e8fe3a9c03e335eaba1dbe62fa0c2db4b91dded0ce3d86efb88b00976168467"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "94d3852e0287ea9136d5a7efe7ed99ef18150fc5d5a998f9e0c946d11c0b03db"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "988141a0e32084bf40bd21bd26c15ed59fc77d01f7b0d2f3ed32b8b1b734e5a8"
    sha256 cellar: :any,                 arm64_linux:       "6445bd0f08d1104f236f022f788fedeb137bf93efe7d6d54dc8990436bda253f"
    sha256 cellar: :any,                 x86_64_linux:      "898734369c9d4c740b4a8e8ff3c99aa1227ce6cedf3c32a659424447c46743a6"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/mdd --version")

    (testpath/"test.md").write <<~MARKDOWN
      # Hello

      Some *text* and `code`.

      | a | b |
      |---|---|
      | 1 | 2 |
    MARKDOWN

    system bin/"mdd", "--render", testpath/"out.png", "--cols", "40", "--rows", "10",
                      "--theme", "light", testpath/"test.md"
    assert_equal "\x89PNG".b, File.binread(testpath/"out.png", 4)
  end
end
