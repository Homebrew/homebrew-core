class Glab < Formula
  desc "Open-source GitLab command-line tool"
  homepage "https://gitlab.com/gitlab-org/cli"
  url "https://gitlab.com/gitlab-org/cli.git",
    tag:      "v1.141.0",
    revision: "891223a45848a277aa6baec87b1dfaa1a336a5c3"
  license "MIT"
  compatibility_version 1
  head "https://gitlab.com/gitlab-org/cli.git", branch: "main"

  no_autobump! because: :bumped_by_upstream

  bottle do
    manifest_sha256 "73ce51e5532254b16d63b34f939ebff9e5831bf359aa3d2b4c571de49aeddc05"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ae4c7b5bf508343923485b0c38386221a1baf551aa9bffa0432738912887c72d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ae4c7b5bf508343923485b0c38386221a1baf551aa9bffa0432738912887c72d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ae4c7b5bf508343923485b0c38386221a1baf551aa9bffa0432738912887c72d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "4bc01c3d5d82192003f6a5d34924f7dc05ccb5b62f744cd96d046779745c4b0b"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "0d3903e4df24de9951d3cd4836b0b47bad249c67773f8cfd1807741e0ac6210f"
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
