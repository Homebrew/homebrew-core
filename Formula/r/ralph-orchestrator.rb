class RalphOrchestrator < Formula
  desc "Multi-agent orchestration framework for autonomous AI task completion"
  homepage "https://github.com/mikeyobrien/ralph-orchestrator"
  url "https://github.com/mikeyobrien/ralph-orchestrator/archive/refs/tags/v2.14.1.tar.gz"
  sha256 "e7081eab46038864e3680186c01456ccc8a0ca89c3412ef295e4237942d288b1"
  license "MIT"
  head "https://github.com/mikeyobrien/ralph-orchestrator.git", branch: "main"

  bottle do
    manifest_sha256 "3c8481b0f439ee112f46af106370dbee7d1ae13974a87240670f87d9d7bffaf4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0ed00744459cfa755dd85cda372f0d424c1502bc0e709afe9bed3d4f52d7c452"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "03b9a682d628686ae7e9961e9088e7cdb30139d07d5401c1c6e78978012cfdda"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3b7430b55434252ef28eccdde725f91b6419d79f97ead1712c7fa7cf4610bee8"
    sha256 cellar: :any,                 arm64_linux:       "21b23cbbc766f263dff76e918c9276bf8d0869352facfd6ee5548f64661d8190"
    sha256 cellar: :any,                 x86_64_linux:      "819ed6ce13e4644d954913b7013c2102a7e954acfcf12b94be50b982d3a21905"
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
