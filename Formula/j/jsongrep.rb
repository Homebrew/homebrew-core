class Jsongrep < Formula
  desc "Query tool for JSON, YAML, TOML, and other structured formats"
  homepage "https://github.com/micahkepe/jsongrep"
  url "https://github.com/micahkepe/jsongrep/archive/refs/tags/v0.11.0.tar.gz"
  sha256 "8721b6b34d658c236d91710e6f794bb7c8844f0447dde0c186e28c3ec744b82f"
  license "MIT"
  head "https://github.com/micahkepe/jsongrep.git", branch: "main"

  bottle do
    manifest_sha256 "7b7928532a9ca0957ac84151a7b225a8fc12fc956dc23c0aab433dc7b79dcd69"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2270c46faa7bf96376c94c17fd1d082331aa13481a2e2cf990f662b90d4962e7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6a64b2104bc9e6a29df9e9ece2e68e3b19d10f93ed2deed7887d181f1c68a5d5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "aeebe70980bf32c52f3168cc8a59357964bcd54e2ff7f611082b5021d8bd7de0"
    sha256 cellar: :any_skip_relocation, arm64_sonoma:      "7f22f19d0c8e48400a2cf06415f5503bd1cebf2cc9dd6ff9f40da0e9cf9b1704"
    sha256 cellar: :any,                 arm64_linux:       "ea334655006e48a68a91a1cc14d13b62b41ab62f8a8bd2667c0daa748de09541"
    sha256 cellar: :any,                 x86_64_linux:      "30c37b071c068beed522c514fadb4f78d8272f54a0693c11a5fd88c9dd6d2ff7"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args

    generate_completions_from_executable(bin/"jg", "--generate", shells: [:bash, :zsh, :fish, :pwsh])
    (man1/"jg.1").write Utils.safe_popen_read(bin/"jg", "--generate", "man")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/jg --version")

    assert_equal "2\n", pipe_output("#{bin}/jg -F bar", '{"foo":1, "bar":2}')
  end
end
