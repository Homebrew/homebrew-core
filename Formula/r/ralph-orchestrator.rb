class RalphOrchestrator < Formula
  desc "Multi-agent orchestration framework for autonomous AI task completion"
  homepage "https://github.com/mikeyobrien/ralph-orchestrator"
  url "https://github.com/mikeyobrien/ralph-orchestrator/archive/refs/tags/v2.13.0.tar.gz"
  sha256 "3604dbf36466c4be86dacefe87cf476281192670787b1ea22fc309f11a64ee60"
  license "MIT"
  head "https://github.com/mikeyobrien/ralph-orchestrator.git", branch: "main"

  bottle do
    manifest_sha256 "085208133cd9d28739cbb1cbf9a2a920ed4a8d5c212bd1aec1c85582e972a436"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "df61b571f97f9b37403f7f9836fd53d9b907627359081c153b63d6ad667dafc8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "42a9d3df63bac09635746071921a240cf62853f61f33430cab0c45a7cbe206f4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a4a4d146eb4d47755a0acbe97a013ae9a6ae968cb4d914dcee6f8b1ceb62ecd3"
    sha256 cellar: :any,                 arm64_linux:       "3e0dcbcadef4be33b6b34ca12a42067d664b9d44a952ee8e063300e995682a98"
    sha256 cellar: :any,                 x86_64_linux:      "8cf623cbf69d5745ccbb412d08951cb8038121395e01b60f4f800dcbe1513453"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/ralph-cli")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/ralph --version")

    system bin/"ralph", "init", "--backend", "claude"
    assert_path_exists testpath/"ralph.yml"
  end
end
