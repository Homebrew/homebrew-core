class Drydock < Formula
  desc "Dashboard for a fleet of Git repositories"
  homepage "https://github.com/yetidevworks/drydock"
  url "https://github.com/yetidevworks/drydock/archive/refs/tags/v1.4.3.tar.gz"
  sha256 "06a716f95e0f0a33674088e8bc6a5c94d96ede7386d231fe42a4426ddbdb3f53"
  license "MIT"
  head "https://github.com/yetidevworks/drydock.git", branch: "main"

  bottle do
    manifest_sha256 "a437ead253aa22fd8a099cfc5573dfe1d8a937db80e147db6e58618b00216733"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "cfbdb4145d1d1978bfa40d4f8529a06f7092deb4c3639c4152e13fdf72a072a5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "03227d7a92e7f9b614addf8f61aa931b9c09e7b6f35a6af5de7f7b4c15633e7c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9fcd6eb79cf157a307a113c1313618f0ba9f28e2b8a566dc6a7bcbf6a7e46029"
    sha256 cellar: :any,                 arm64_linux:       "36ad33c028ea4afed06bbe22a916f50fcfb65acd2f83754ce6070d65591e6ccd"
    sha256 cellar: :any,                 x86_64_linux:      "cd5f384c53a79903e4df88992e6827effdb6762681dab4e03f36d99c7bc5b2dd"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/drydock")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/drydock --version")

    output = shell_output("#{bin}/drydock config show")
    assert_match 'roots = ["~/Projects"]', output
  end
end
