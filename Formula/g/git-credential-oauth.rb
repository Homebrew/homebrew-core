class GitCredentialOauth < Formula
  desc "Git credential helper that authenticates in browser using OAuth"
  homepage "https://github.com/hickford/git-credential-oauth"
  url "https://github.com/hickford/git-credential-oauth/archive/refs/tags/v0.19.0.tar.gz"
  sha256 "52ea0cfc2c9b149fa3319a735cc85f13ccbe9fb7c05e3f4cbd8401e7783594b8"
  license "Apache-2.0"
  head "https://github.com/hickford/git-credential-oauth.git", branch: "main"

  bottle do
    manifest_sha256 "269edef2e76eaa0db3943aff8663c8ed484868b44620762a0fcdc61c87ccebc9"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ae00d7d0a7611647822cd8a39f3210d1947f875e397ad35ce298af62044c5490"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ae00d7d0a7611647822cd8a39f3210d1947f875e397ad35ce298af62044c5490"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ae00d7d0a7611647822cd8a39f3210d1947f875e397ad35ce298af62044c5490"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "105d7f2a9efc6952e1b5b961b24cb000195cdd2aefdc05637b4fa35e911e1ca5"
    sha256 cellar: :any,                 x86_64_linux:      "34d3ea53555a41c04aacdd160a1eed03876d8916622f42ec37ac6cdc7700c1b5"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}")
  end

  test do
    assert_match "git-credential-oauth #{version}", shell_output("#{bin}/git-credential-oauth -verbose 2>&1", 2)
  end
end
