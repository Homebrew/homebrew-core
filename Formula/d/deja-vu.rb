class DejaVu < Formula
  desc "Local searchable memory over the session histories of coding agents"
  homepage "https://github.com/vshulcz/deja-vu"
  url "https://github.com/vshulcz/deja-vu/archive/refs/tags/v0.25.2.tar.gz"
  sha256 "29ef2eaf6af530c8b97f6446cabe641139a59866d5b1a377df5e5c8255f626c0"
  license "MIT"
  head "https://github.com/vshulcz/deja-vu.git", branch: "main"

  bottle do
    manifest_sha256 "edb01eef9582ce09dad322f5c5089935616c3c0ba2d83f4a0c66907972f2f02f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "980fa45708036b1e64a81c1cc55b021ac1b8c6e38fe6216c254a0805b9f65df5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "980fa45708036b1e64a81c1cc55b021ac1b8c6e38fe6216c254a0805b9f65df5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "980fa45708036b1e64a81c1cc55b021ac1b8c6e38fe6216c254a0805b9f65df5"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "5c4e2116bfa0fb45fe653581dfa28980b79b026b5effb70a443ee53a1f785768"
    sha256 cellar: :any,                 x86_64_linux:      "31229f920b72072cc6e3f6dbc07dadbcec1add5314f2a2276da933b646653a10"
  end

  depends_on "go" => :build

  conflicts_with "deja", because: "both install `deja` binaries"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X main.version=#{version}"
    system "go", "build", *std_go_args(ldflags:, output: bin/"deja"), "./cmd/deja"

    generate_completions_from_executable(bin/"deja", "completion")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/deja version")
    assert_match '"schema_version": 2', shell_output("#{bin}/deja doctor --json --offline")
    assert_match "no matches", shell_output("#{bin}/deja search nothing-is-indexed-here 2>&1")
  end
end
