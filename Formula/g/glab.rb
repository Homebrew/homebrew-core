class Glab < Formula
  desc "Open-source GitLab command-line tool"
  homepage "https://gitlab.com/gitlab-org/cli"
  url "https://gitlab.com/gitlab-org/cli.git",
    tag:      "v1.134.0",
    revision: "589b73a5b7ab21689e28cf26176bd5a4b589df16"
  license "MIT"
  compatibility_version 1
  head "https://gitlab.com/gitlab-org/cli.git", branch: "main"

  no_autobump! because: :bumped_by_upstream

  bottle do
    manifest_sha256 "77d134014ed9234335dcfdfd02f0d45f6c3526de4397bac3b8ea78a1a1619448"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3bebc3ba9c13673b241f58ad697b8118897ef87c856e30a7af4c3c03b7641869"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3bebc3ba9c13673b241f58ad697b8118897ef87c856e30a7af4c3c03b7641869"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3bebc3ba9c13673b241f58ad697b8118897ef87c856e30a7af4c3c03b7641869"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c6bdcace7ef26cd8395eaeb0ab643df999ed2fb7d740d4b2d351bfb73a1ce451"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "41271ec80c4fdb8723c0ce885e2ce7277d6411bc766cd0f544a1d83360f4c830"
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
