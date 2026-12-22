class Gh < Formula
  desc "GitHub command-line tool"
  homepage "https://cli.github.com/"
  url "https://github.com/cli/cli/archive/refs/tags/v2.108.0.tar.gz"
  sha256 "930990fcedc2df8f434a0552c84619465bae4934713c04a5dc8286e5027d7b99"
  license "MIT"
  compatibility_version 1
  head "https://github.com/cli/cli.git", branch: "trunk"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "08f1c9df16c57bfa5c69b1aadae9133f1f71c916b675272a7d2058ed6fc2e15a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c1015d52b02ed1917ca2a944b0769e1d047fec657105abc17837dba49dd8761c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b1ab32a322dcd89df7cd42b0c14369d5cca20d96895e180ef9aa8466e57e68a1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "827be5585b4fb5311d4fb234b3ff5a85efb2606b1029fa1061219cbf222c6dff"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9019e5f88a56076ee10a98094ebdc194995c919d2cbda74e46f71df43794c434"
    sha256 cellar: :any,                 x86_64_linux:      "f0d1c172dfefd80e2661001eda293c8d59a720dc871c5a5e591e886ae4e59693"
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
