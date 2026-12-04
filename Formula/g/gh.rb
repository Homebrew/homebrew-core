class Gh < Formula
  desc "GitHub command-line tool"
  homepage "https://cli.github.com/"
  url "https://github.com/cli/cli/archive/refs/tags/v2.106.1.tar.gz"
  sha256 "d466990f0fd150049e82d780b4144f950bc40c1e163945f42909a26d7a882544"
  license "MIT"
  compatibility_version 1
  head "https://github.com/cli/cli.git", branch: "trunk"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "d3a30bd550d682a401fc379cbc1bd979acb4b38248a7f3190eb6dc9de5cace98"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "def67c635ff2b7157e9c44dd22763eb4799473d73beb0cd189bf5a090d1ce463"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "214ddc5a57e518b94c03d2d5e66f27efbb1f8b3fac89bcda7cda302f2ec1773d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2c10a7e2aab910f9770719298c8145362b1f03327a57e4783ec93cde5a9c1612"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "89e79b1576a55d874b3390020edf5b658d482b2fd9ffb30e07d1ccf8314dfa25"
    sha256 cellar: :any,                 x86_64_linux:      "f533003f1ae630e82ba5660c13933b3190430e26cf73cd8c14361b3c91830fbd"
  end

  depends_on "go" => :build

  allow_network_access! :build

  def install
    gh_version = if build.stable?
      version.to_s
    else
      Utils.safe_popen_read("git", "describe", "--tags", "--dirty").chomp
    end

    ldflags = %w[-s -w]
    ENV.prepend_path "PATH", buildpath/"bin"

    with_env(
      "GH_VERSION"   => gh_version,
      "GOBIN"        => buildpath/"bin",
      "GO_LDFLAGS"   => ldflags.join(" "),
      "GO_BUILDTAGS" => "updateable",
    ) do
      system "make", "licenses"
      system "make", "bin/gh", "manpages"
    end
    bin.install "bin/gh"
    man1.install buildpath.glob("share/man/man1/gh*.1")
    generate_completions_from_executable(bin/"gh", "completion", "-s")
  end

  test do
    assert_match "gh version #{version}", shell_output("#{bin}/gh --version")
    assert_match "Work with GitHub issues", shell_output("#{bin}/gh issue 2>&1")
    assert_match "Work with GitHub pull requests", shell_output("#{bin}/gh pr 2>&1")
    assert_match "GitHub CLI third-party dependencies", shell_output("#{bin}/gh licenses")
  end
end
