class Dstask < Formula
  desc "Git-powered personal task tracker"
  homepage "https://github.com/naggie/dstask"
  url "https://github.com/naggie/dstask/archive/refs/tags/v1.4.0.tar.gz"
  sha256 "9532f691631c0364fc6e4f5f990e556e37ce78217c5c27a26ca75b9ae2b8f8bb"
  license "MIT"
  head "https://github.com/naggie/dstask.git", branch: "master"

  bottle do
    manifest_sha256 "ec316d961889eb0bca51ef9ea7ee51fe5e40a79cef9d23e5a28803b17bd50ef4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "fc796550eb87b2d07127ac5beb43f853b6ed2ede1781e9cacb20f8db91ab7bfb"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "fc796550eb87b2d07127ac5beb43f853b6ed2ede1781e9cacb20f8db91ab7bfb"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "fc796550eb87b2d07127ac5beb43f853b6ed2ede1781e9cacb20f8db91ab7bfb"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "52cb9789a6f8066f34face3d5df810e51bbbb34212fdcb864a25feaa0d816e1c"
    sha256 cellar: :any,                 x86_64_linux:      "5aed7477ff16726f34f0a6a30038df86019e46204910c824a03f7c2e8716a528"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/naggie/dstask.GIT_COMMIT=#{tap.user}
      -X github.com/naggie/dstask.VERSION=#{version}
      -X github.com/naggie/dstask.BUILD_DATE=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:), "./cmd/dstask"
    system "go", "build", *std_go_args(ldflags:, output: bin/"dstask-import"), "./cmd/dstask-import"

    bash_completion.install "completions/bash.sh" => "dstask"
    fish_completion.install "completions/completions.fish" => "dstask.fish"
    zsh_completion.install "completions/zsh.sh" => "_dstask"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/dstask version")

    mkdir ".dstask" do
      system "git", "init"
      system "git", "config", "user.name", "BrewTestBot"
      system "git", "config", "user.email", "BrewTestBot@test.com"
    end

    system bin/"dstask", "add", "Brew the brew"
    system bin/"dstask", "start", "1"
    assert_match "Brew the brew", shell_output("#{bin}/dstask show-active")
    system bin/"dstask", "done", "1"
  end
end
