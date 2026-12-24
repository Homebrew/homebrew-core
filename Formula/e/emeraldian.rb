class Emeraldian < Formula
  desc "Terminal UI for Obsidian vaults, with a graph and an assistant"
  homepage "https://github.com/iamrohithrnair/emeraldian"
  url "https://github.com/iamrohithrnair/emeraldian/archive/refs/tags/v0.10.3.tar.gz"
  sha256 "ce76c3bafa59b0955cf1d75ec01be0491513ba9e32acec81fb09b353caf4b07e"
  license "GPL-3.0-or-later"
  head "https://github.com/iamrohithrnair/emeraldian.git", branch: "main"

  bottle do
    manifest_sha256 "637cdc15c82cfa8b5d2444188feb62cb5fe9d1b4bfa57643938d403400353915"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "938f3966711e9389967feb4680c986005d21854881dfec765f7f6f89ddad1007"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "590e4789cca90a85b220761098fac7797d4de9da5e58829fa121388cc44c3e2a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3e786b26e721271965db8084815504bd84252009658369e79886b1024fc5aef3"
    sha256 cellar: :any,                 arm64_linux:       "d41ed1c7511a8cf88d5439d06dce5027d4a865ff2b3a46716c8089b79e80b406"
    sha256 cellar: :any,                 x86_64_linux:      "34097fce8b37639d44f83beddee03c54ed073059c296cf9e4b4f4fb6d717d502"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/emeraldian")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/emeraldian --version")

    assert_equal "No vaults are registered with Obsidian on this machine.\n",
      shell_output("#{bin}/emeraldian --list-vaults")
  end
end
