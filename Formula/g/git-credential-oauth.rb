class GitCredentialOauth < Formula
  desc "Git credential helper that authenticates in browser using OAuth"
  homepage "https://github.com/hickford/git-credential-oauth"
  url "https://github.com/hickford/git-credential-oauth/archive/refs/tags/v0.19.0.tar.gz"
  sha256 "52ea0cfc2c9b149fa3319a735cc85f13ccbe9fb7c05e3f4cbd8401e7783594b8"
  license "Apache-2.0"
  head "https://github.com/hickford/git-credential-oauth.git", branch: "main"

  bottle do
    manifest_sha256 "f42f15a9f0996de84dc5d6dff43389661e65d046c8021ffff75e24b1b9414490"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "93e8713b8def62abc3c0968dd2e5106142f799fb3db78f2c247970ea0776e31e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "93e8713b8def62abc3c0968dd2e5106142f799fb3db78f2c247970ea0776e31e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "93e8713b8def62abc3c0968dd2e5106142f799fb3db78f2c247970ea0776e31e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f4a25cc95ba0eb13267eb0b412a111d9bc653412000df4c4887349e26eb91427"
    sha256 cellar: :any,                 x86_64_linux:      "82bcd4aad1f04019f25e658169819535d7f9269fdd3fb33aaf066e4b8724b438"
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
