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
    rebuild 1
    manifest_sha256 "54961076b06e9810f6d6e539575c626da68bc48193dd85b1298b4071828e5dbb"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "cd6587688ca2a1099f04731675c34eab6347b65163afbbc50f6e5d5ff842187e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "cd6587688ca2a1099f04731675c34eab6347b65163afbbc50f6e5d5ff842187e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "cd6587688ca2a1099f04731675c34eab6347b65163afbbc50f6e5d5ff842187e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "05269b9cac1b9bc65ef1fae64b10fc42d746f324d49fbf0c50c1d895723dbf6b"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "a152164c1d55ff53f4fe970955b1be88fa54b61115b578941d6a1259ed41cb8b"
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
