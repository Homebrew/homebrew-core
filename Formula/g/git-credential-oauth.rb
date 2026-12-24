class GitCredentialOauth < Formula
  desc "Git credential helper that authenticates in browser using OAuth"
  homepage "https://github.com/hickford/git-credential-oauth"
  url "https://github.com/hickford/git-credential-oauth/archive/refs/tags/v0.18.1.tar.gz"
  sha256 "4d361ed2537ed8f5aac101bcb184a386798afd5cb21df9615bfd020802052ba9"
  license "Apache-2.0"
  head "https://github.com/hickford/git-credential-oauth.git", branch: "main"

  bottle do
    manifest_sha256 "a7d5ed1232e87e93020910fe75a5c67e5b9290a4788428c26742df2882f43fbf"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "67031ddbbab7890be470f2599933124d662c6a0f09b03473f1079ebeb75b1201"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "67031ddbbab7890be470f2599933124d662c6a0f09b03473f1079ebeb75b1201"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "67031ddbbab7890be470f2599933124d662c6a0f09b03473f1079ebeb75b1201"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "14faa4d7ba350b9d28e14e1f27382dd9429f029d58073cb73afa63ae62cbfb1c"
    sha256 cellar: :any,                 x86_64_linux:      "af2badbb6e7aa4cb318f835e16cd42f93cb3b1c88c072d60e204477da9408449"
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
