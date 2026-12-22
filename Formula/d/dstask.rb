class Dstask < Formula
  desc "Git-powered personal task tracker"
  homepage "https://github.com/naggie/dstask"
  url "https://github.com/naggie/dstask/archive/refs/tags/v1.3.0.tar.gz"
  sha256 "15ad4db9c5f1999e748d8a78b13b9a93078ffbca312bf6d3c8bb93c1bee5ce2d"
  license "MIT"
  head "https://github.com/naggie/dstask.git", branch: "master"

  bottle do
    manifest_sha256 "5fc34e472f33bfaa013f3de922f1c3e5bd703978058c99fa854cdb6d7f14db85"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "bc92ac9067439dabd7c9c97377490014d400d025255bc27105e157b6dcf7572e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "bc92ac9067439dabd7c9c97377490014d400d025255bc27105e157b6dcf7572e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "bc92ac9067439dabd7c9c97377490014d400d025255bc27105e157b6dcf7572e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "4f278c6e727afc099cf21683c0c2eab45273334a009883fb27144189ca9b7168"
    sha256 cellar: :any,                 x86_64_linux:      "00c068265ef14ce55a3fcbb15e6f2cab2925eddbb3a95494ec09d1e66d79aee1"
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
