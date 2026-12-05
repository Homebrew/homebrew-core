class Gomi < Formula
  desc "Functions like rm but with the ability to restore files"
  homepage "https://gomi.dev"
  url "https://github.com/babarot/gomi/archive/refs/tags/v1.14.0.tar.gz"
  sha256 "e1e8f28db030a7b9b81a78e57838336699142138e354c32a754d0f49177e6e0b"
  license "MIT"
  head "https://github.com/babarot/gomi.git", branch: "main"

  bottle do
    manifest_sha256 "d6dc12a5ff58bc9d6db7b51ebafcebf15cb599b4cc968954d2ed4b7066106098"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ac17dd256067de2948c2483c338e7cd40327a1f5a761b3322783a0a61ee4ca4f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ac17dd256067de2948c2483c338e7cd40327a1f5a761b3322783a0a61ee4ca4f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ac17dd256067de2948c2483c338e7cd40327a1f5a761b3322783a0a61ee4ca4f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "6b31029269d502ef0dc22a7152a9d336239e36a4ed235d15b372eaa711d6324a"
    sha256 cellar: :any,                 x86_64_linux:      "3958b3020ae578dc29eb1edad7b13ab95840f0703e08929c06020fb1ce7fb486"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X main.version=v#{version}
      -X main.revision=#{tap.user}
      -X main.buildDate=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:)
  end

  test do
    ENV["TMPDIR"] = testpath

    # Create a trash directory
    mkdir ".gomi"

    assert_match version.to_s, shell_output("#{bin}/gomi --version")

    (testpath/"trash").write <<~TEXT
      Homebrew
    TEXT

    # Restoring is done in an interactive prompt, so we only test deletion.
    assert_path_exists testpath/"trash"
    system bin/"gomi", "trash"
    refute_path_exists testpath/"trash"
  end
end
