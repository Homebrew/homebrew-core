class Glab < Formula
  desc "Open-source GitLab command-line tool"
  homepage "https://gitlab.com/gitlab-org/cli"
  url "https://gitlab.com/gitlab-org/cli.git",
    tag:      "v1.135.0",
    revision: "97b6c4d8327a8c49a4059d71a4a8fff8c78bec5f"
  license "MIT"
  compatibility_version 1
  head "https://gitlab.com/gitlab-org/cli.git", branch: "main"

  no_autobump! because: :bumped_by_upstream

  bottle do
    manifest_sha256 "c0f0631b294fd8da3bc885a7b4b47902d600df505e51625e50fb98a1075ba5ad"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c9ba5c2bece25567e198f45c8620bbb9df5aec7473464914da6322d01364bb03"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c9ba5c2bece25567e198f45c8620bbb9df5aec7473464914da6322d01364bb03"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c9ba5c2bece25567e198f45c8620bbb9df5aec7473464914da6322d01364bb03"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "5f1d1b20a13cdc4d92a79ae1b4e3001f380299a41dbba97a9b1cfeae0e34caaa"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "90886e6de3c61092b7b6199caa3222431992bb36189851292618ee8d1a44c49b"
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
