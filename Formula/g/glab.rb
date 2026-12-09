class Glab < Formula
  desc "Open-source GitLab command-line tool"
  homepage "https://gitlab.com/gitlab-org/cli"
  url "https://gitlab.com/gitlab-org/cli.git",
    tag:      "v1.138.0",
    revision: "5babdc6deb03fa7233f6ca7a59f3f1219d969de7"
  license "MIT"
  compatibility_version 1
  head "https://gitlab.com/gitlab-org/cli.git", branch: "main"

  no_autobump! because: :bumped_by_upstream

  bottle do
    manifest_sha256 "906fd916693e06c2df2a0f10e721d6a764e5e066290f7055300565289e79527c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6b738eee44c75109103689e19de5b18c1b4630185f57f38ebe3953aef82b3756"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6b738eee44c75109103689e19de5b18c1b4630185f57f38ebe3953aef82b3756"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6b738eee44c75109103689e19de5b18c1b4630185f57f38ebe3953aef82b3756"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d17aa1be8979f5a5b1fcba6d8037316f9d31b4e971c8eda53bd08207d71f82e3"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "43a8eec73b11a3fc0aa1a2c25f3f9e4d705d35c551321e4a3d85e75735449abf"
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
