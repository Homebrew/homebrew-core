class Glab < Formula
  desc "Open-source GitLab command-line tool"
  homepage "https://gitlab.com/gitlab-org/cli"
  url "https://gitlab.com/gitlab-org/cli.git",
    tag:      "v1.140.0",
    revision: "4f7fcdcd05f877a586ed541e6e19a3395c7d5c1c"
  license "MIT"
  compatibility_version 1
  head "https://gitlab.com/gitlab-org/cli.git", branch: "main"

  no_autobump! because: :bumped_by_upstream

  bottle do
    manifest_sha256 "aa7486b83c4a2615351fdc8b124ae8fc55506c92895d9095e3127db0c4747d8f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f776c8292ec52a290bf879dfc9f55d85e45785c44f74bd23221bece1bc5dda29"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f776c8292ec52a290bf879dfc9f55d85e45785c44f74bd23221bece1bc5dda29"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f776c8292ec52a290bf879dfc9f55d85e45785c44f74bd23221bece1bc5dda29"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f4117cde6c30d5e581ab65e9ad386f5beaf5cda70fd9a0b7c5088d34ef5a0f0b"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "4e192cfa2b8a3ebc82419956ce073bf3d7c08319761b3c8595656e78b346a2f7"
  end

  depends_on "go" => :build

  # `test do` block queries the GitLab API
  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "1" if OS.mac?
    system "make"
    bin.install "bin/glab"
    generate_completions_from_executable(bin/"glab", "completion", "--shell")

    system "make", "manpage"
    man1.install buildpath.glob("share/man/man1/*.1")
  end

  test do
    system "git", "clone", "https://gitlab.com/cli-automated-testing/homebrew-testing.git"
    cd "homebrew-testing" do
      assert_match "Matt Nohr", shell_output("#{bin}/glab repo contributors")
      assert_match "This is a test issue", shell_output("#{bin}/glab issue list --all")
    end
  end
end
