class Render < Formula
  desc "Command-line interface for Render"
  homepage "https://render.com/docs/cli"
  url "https://github.com/render-oss/cli/archive/refs/tags/v2.41.1.tar.gz"
  sha256 "e9f5a4eb990a9fd3c495ed7b441c9a87add988f6af738beaedb4cdb8308b6b51"
  license "Apache-2.0"
  head "https://github.com/render-oss/cli.git", branch: "main"

  bottle do
    manifest_sha256 "640a129daf22e01099f0f3d21debe0f01813da2721715e8cb65160d27d6f2e93"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2a3a20b623fe109d15ac44c9f5424b517a3f6fe296d889ed5703a601da181594"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2a3a20b623fe109d15ac44c9f5424b517a3f6fe296d889ed5703a601da181594"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2a3a20b623fe109d15ac44c9f5424b517a3f6fe296d889ed5703a601da181594"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "db3ecf301d2e2833f2cc575f7757257bc338fbe5d0e92678c616959feb21b6d2"
    sha256 cellar: :any,                 x86_64_linux:      "a72f6949823ad0a696cfe05629f5e6f56209dbfaba3a13eaac10db2c60c61b7f"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[-X github.com/render-oss/cli/pkg/cfg.Version=#{version}]
    system "go", "build", *std_go_args(ldflags:)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/render --version")

    output = shell_output("#{bin}/render services -o json 2>&1", 1)
    assert_match "Error: no workspace set. Use `render workspace set` to set a workspace", output
  end
end
