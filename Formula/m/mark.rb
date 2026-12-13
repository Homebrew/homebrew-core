class Mark < Formula
  desc "Sync your markdown files with Confluence pages"
  homepage "https://samizdat.dev"
  url "https://github.com/kovetskiy/mark/archive/refs/tags/v17.5.0.tar.gz"
  sha256 "15c782cd4f08a06a8c6eb1597caaebad17e59e83db428667f5053cb799596649"
  license "Apache-2.0"
  head "https://github.com/kovetskiy/mark.git", branch: "master"

  bottle do
    manifest_sha256 "88bcef26c1e7096596a994a9fc3bc4ce83f53212ff0bbf04ea189ab815cb3777"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "25c1e5c9263c9c7128b4c4a8fa37849c030f85132646a7a272382a6a7320fad0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "25c1e5c9263c9c7128b4c4a8fa37849c030f85132646a7a272382a6a7320fad0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "25c1e5c9263c9c7128b4c4a8fa37849c030f85132646a7a272382a6a7320fad0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "35e989ee82a09b49d09848575ebd61e024dce4f5e8c473349d159ed9b380f0cb"
    sha256 cellar: :any,                 x86_64_linux:      "d17e83a219070f25a0ce02e2dbd77c7f49dc3cf82de548076ccaef55f2a78bdb"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: :goreleaser), "./cmd/mark"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/mark --version")

    (testpath/"test.md").write <<~MARKDOWN
      # Hello Homebrew
    MARKDOWN

    touch testpath/"mark.toml"
    output = shell_output("#{bin}/mark --config mark.toml publish 2>&1", 1)
    assert_match "confluence base URL should be specified", output
  end
end
