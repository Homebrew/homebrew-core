class Emeraldian < Formula
  desc "Terminal UI for Obsidian vaults, with a graph and an assistant"
  homepage "https://github.com/iamrohithrnair/emeraldian"
  url "https://github.com/iamrohithrnair/emeraldian/archive/refs/tags/v0.10.4.tar.gz"
  sha256 "4ab6f4e5b1ec371b66371a20c4b65f4879d9d7d88c5450dc7e7a19351912f6cf"
  license "GPL-3.0-or-later"
  head "https://github.com/iamrohithrnair/emeraldian.git", branch: "main"

  bottle do
    manifest_sha256 "542fe5a2e287f704760c528937ee2314409098feebc5d8f90b7ddcaaa7ace0f9"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "66734dd127a625ebdc5b926a66ed2ae0efe7dacaf0f5c78065daaf03e0062658"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e9b266d51767f12d32a46e8f4d3c9373166ff435f29a4afdf0edb3b2148e5ea1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "879cb512e1928feec284fe260b1da6a027ee8c46f7f5948a27515335dd3fba91"
    sha256 cellar: :any,                 arm64_linux:       "9680d509d3fcb474caef1ed4a05a8b6b0595b529505725f89afeee99ff8a5d21"
    sha256 cellar: :any,                 x86_64_linux:      "3965fac5125148c9f3dffb1440863a6c8eadd095867993aa1af3d1dfb527c906"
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
