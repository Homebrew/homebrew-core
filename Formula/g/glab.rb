class Glab < Formula
  desc "Open-source GitLab command-line tool"
  homepage "https://gitlab.com/gitlab-org/cli"
  url "https://gitlab.com/gitlab-org/cli.git",
    tag:      "v1.137.0",
    revision: "fe8788b4cf117b6ca6737bdd9dc09c4086f61985"
  license "MIT"
  compatibility_version 1
  head "https://gitlab.com/gitlab-org/cli.git", branch: "main"

  no_autobump! because: :bumped_by_upstream

  bottle do
    manifest_sha256 "53fcc7a2cd2bd97710185303e480f149c080f7b004b1ae77eed67e03fcc754d8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4d9e4edd2eb1b698387b148f56abae46e5114aa0118b253e3569ad86c8b8e2ae"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4d9e4edd2eb1b698387b148f56abae46e5114aa0118b253e3569ad86c8b8e2ae"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4d9e4edd2eb1b698387b148f56abae46e5114aa0118b253e3569ad86c8b8e2ae"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b31312712426980a0f7bae1546f4c8a30c08b78f4fe1840a37fde92b908136b7"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "210c3c1fb723f7bc995c82f5905288e9570c2c1164a21cdbbe5c0f8ea444a810"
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
  end

  test do
    system "git", "clone", "https://gitlab.com/cli-automated-testing/homebrew-testing.git"
    cd "homebrew-testing" do
      assert_match "Matt Nohr", shell_output("#{bin}/glab repo contributors")
      assert_match "This is a test issue", shell_output("#{bin}/glab issue list --all")
    end
  end
end
