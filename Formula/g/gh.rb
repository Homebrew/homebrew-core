class Gh < Formula
  desc "GitHub command-line tool"
  homepage "https://cli.github.com/"
  url "https://github.com/cli/cli/archive/refs/tags/v2.107.0.tar.gz"
  sha256 "ad3c9d7e9c307940753d0c7121563e33e5c1f7d5912f3a6cdba97c2cbce9b2b6"
  license "MIT"
  compatibility_version 1
  head "https://github.com/cli/cli.git", branch: "trunk"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "951755d09735d6317f6b55d65ef33b9f14fbd2c55b7091c5fe25865f7922e089"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "02ddafd176e3469c264ce768128e5cc32ad61cfcec5fc9b8ea4a84ef2621e10d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e5f73ad86c6bb39e8b6854c3d00bbebd78835b1a053d7cafde963b825432d732"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ed8b2fab5b94c52c191cad13df7ac941137b2cf58e69e0184692fc7a2acf3c35"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "49f827c2e145fce9175d9dc78a7c7eebeae5e1cb173b42bb2240bfab81b7dd8c"
    sha256 cellar: :any,                 x86_64_linux:      "feac844db06af6e583deda9e313e4e330443ace0a4824495379ecb16d27f402e"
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
