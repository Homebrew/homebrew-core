class Pscale < Formula
  desc "CLI for PlanetScale Database"
  homepage "https://www.planetscale.com/"
  url "https://github.com/planetscale/cli/archive/refs/tags/v0.358.0.tar.gz"
  sha256 "96ef4bb59d6c028e4398b4278bee9b9ce33ff9a8637ea911af1a15b336139908"
  license "Apache-2.0"
  head "https://github.com/planetscale/cli.git", branch: "main"

  bottle do
    manifest_sha256 "2755eef7040cfbd811701c0b9d4429413266ce1ffe0c0017445f3fa2063cebfb"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8112953df93ac0d704123bd8bb00aa01289a05fafbe90767c19cd16327a21eba"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5fa783ebe80957b2b5520ac8cf118ebd009c5b1dff2722b02294028181476662"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6ee9bca152c62af6963bba5a9efcea74e971704460fd28771e1182985c0ccaae"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c1c2bcc4709963d585aa7e8ec8f7b954a422572d905393643fdb4bebd9c2ce3a"
    sha256 cellar: :any,                 x86_64_linux:      "575982c2225d608f52cf1545de8c256b52e265ed1cfc66140b6153396883e658"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: :goreleaser), "./cmd/pscale"

    generate_completions_from_executable(bin/"pscale", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/pscale version")

    assert_match "Error: not authenticated yet", shell_output("#{bin}/pscale org list 2>&1", 2)
  end
end
