class Glab < Formula
  desc "Open-source GitLab command-line tool"
  homepage "https://gitlab.com/gitlab-org/cli"
  url "https://gitlab.com/gitlab-org/cli.git",
    tag:      "v1.139.0",
    revision: "98e158fceb0268f14ba088c85194a0d1db9c856e"
  license "MIT"
  compatibility_version 1
  head "https://gitlab.com/gitlab-org/cli.git", branch: "main"

  no_autobump! because: :bumped_by_upstream

  bottle do
    manifest_sha256 "2245f6a7df0439c7390f77e92e07181c9867837437e0bce1f3dcbbfd37d3e342"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "844b9227da07d5911fe21a72e6d26fcbd8eea3b36591af2fd146cfa530fe1a0e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "844b9227da07d5911fe21a72e6d26fcbd8eea3b36591af2fd146cfa530fe1a0e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "844b9227da07d5911fe21a72e6d26fcbd8eea3b36591af2fd146cfa530fe1a0e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "192c86385f498bfa0846583ea7bd9f99147753677e6b6778c5c8962f592bde32"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "75e39dc9a796fa53f82375dc1cf2e464691802146eddfa8de000dc965cba582d"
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
