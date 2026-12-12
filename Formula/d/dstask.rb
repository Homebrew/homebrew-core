class Dstask < Formula
  desc "Git-powered personal task tracker"
  homepage "https://github.com/naggie/dstask"
  url "https://github.com/naggie/dstask/archive/refs/tags/v1.2.0.tar.gz"
  sha256 "b3128e88b4d55ff335e6ca61e04034c04fc7734952283bb66f74641b455c3c2a"
  license "MIT"
  head "https://github.com/naggie/dstask.git", branch: "master"

  bottle do
    manifest_sha256 "f11f71ded51643f4e11e6ff6cd5b1b3c8d8db9e42246581cb0f0671961d1394f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a1bbdda8a1453d4da583ad7c903675a78a40b4d1d8d0cf8d5cff4a4869d98b46"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a1bbdda8a1453d4da583ad7c903675a78a40b4d1d8d0cf8d5cff4a4869d98b46"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a1bbdda8a1453d4da583ad7c903675a78a40b4d1d8d0cf8d5cff4a4869d98b46"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "8ab045d545d3f0061b2bf6faf2a1af44a6384e4a955d7686e31f842c5c525ccc"
    sha256 cellar: :any,                 x86_64_linux:      "8e69f91f95236f937eb8cfdc4045afa00c1a9c828ff20c3ebe454e8ad0157151"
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
