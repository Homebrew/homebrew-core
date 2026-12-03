class Llmfit < Formula
  desc "Find what models run on your hardware"
  homepage "https://github.com/AlexsJones/llmfit"
  url "https://static.crates.io/crates/llmfit/llmfit-1.1.22.crate"
  sha256 "b9b999b1970911ff560757291d08aeeee853336f25d097d99ba547ccf9e1471a"
  license "MIT"
  head "https://github.com/AlexsJones/llmfit.git", branch: "main"

  bottle do
    manifest_sha256 "107c77e284eae6358bfce92769dae8293942448284827530c19ab48296b03fc5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "44aab5bb901ca4479f2ec78d317de70d9b6b83140da2d1ad192be86138dc5d32"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b89f4fba1ab40bef7586866b3edb916ff97339a72b4030a9596afd11abe2437d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f951931dbd4ccf51974ab3e01445f49440bd0019e021a30f7bd60cf67746d7b2"
    sha256 cellar: :any,                 arm64_linux:       "6b3af8250c11ca68d2a3ab363e4d4c7b7cf57f1c3501f31a5dbe1b8b8eafe6d2"
    sha256 cellar: :any,                 x86_64_linux:      "de686cceccf5c980a134337066724487ecb2d96b09b8416a2e14a625601f5bc6"
  end

  depends_on "rust" => :build

  allow_network_access! :test

  def fetch
    system "cargo", "fetch", "--locked"
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/llmfit --version")
    assert_match(/Found \d+ model\(s\)/i, shell_output("#{bin}/llmfit search llama"))
  end
end
