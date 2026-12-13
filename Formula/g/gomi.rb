class Gomi < Formula
  desc "Functions like rm but with the ability to restore files"
  homepage "https://gomi.dev"
  url "https://github.com/babarot/gomi/archive/refs/tags/v1.14.1.tar.gz"
  sha256 "c93afd2aaf191d332a0c57da5503b37f36907c805716718071b3b1fcf15263ca"
  license "MIT"
  head "https://github.com/babarot/gomi.git", branch: "main"

  bottle do
    manifest_sha256 "a3b8bdac25ea38426bd26c0604c0fb0124fb74d7dd0920d4f49be6f41b1e9c4b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "26a5fdbb6cdc406be390b42de22d152a7ceeed5c5b16881fbfee48227cfd1327"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "26a5fdbb6cdc406be390b42de22d152a7ceeed5c5b16881fbfee48227cfd1327"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "26a5fdbb6cdc406be390b42de22d152a7ceeed5c5b16881fbfee48227cfd1327"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c750d36b0148931215d1cbe35c5b9ef32851f9c7b03562b26c92d21eb75487d3"
    sha256 cellar: :any,                 x86_64_linux:      "69470918a2baf4801c0e24164c76e72ffe9d20c40461261affdff74efbce433a"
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
