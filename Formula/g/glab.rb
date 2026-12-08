class Glab < Formula
  desc "Open-source GitLab command-line tool"
  homepage "https://gitlab.com/gitlab-org/cli"
  url "https://gitlab.com/gitlab-org/cli.git",
    tag:      "v1.136.0",
    revision: "bf1be9739f45835bad0e65799f879eb4bdb41625"
  license "MIT"
  compatibility_version 1
  head "https://gitlab.com/gitlab-org/cli.git", branch: "main"

  no_autobump! because: :bumped_by_upstream

  bottle do
    manifest_sha256 "670c46ace5e79c87f540a5eae7a12f3edb7313ef0845cdd4570725d9b36742b4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "00aae540a0f8dc44fb7773cc0f904eb7c6855158a091d957f88d55b622d4a635"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "00aae540a0f8dc44fb7773cc0f904eb7c6855158a091d957f88d55b622d4a635"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "00aae540a0f8dc44fb7773cc0f904eb7c6855158a091d957f88d55b622d4a635"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9baedd8058a093ce919ae3bb4f838db0b480a9d14ede5ec4cdec7bde83a5058b"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "0880cc59bfa35622110239e7326f167a15e9fa8e4f019c3f6084f3b6f15340c9"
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
