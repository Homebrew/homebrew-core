class RustfsCli < Formula
  desc "S3-compatible command-line client written in Rust"
  homepage "https://github.com/rustfs/cli"
  url "https://github.com/rustfs/cli/archive/refs/tags/v0.1.40.tar.gz"
  sha256 "a91c461bcb48e0d47c004004e500c35a1940ef5136c6d083c62b893105e505b7"
  license "Apache-2.0"
  head "https://github.com/rustfs/cli.git", branch: "main"

  bottle do
    manifest_sha256 "bfa0755bc3c1304286d84b72abd9059e69094830c5be61e9e8a812a88b5f0b9b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4e409715587c20cc21cd9fddd187dc536c65eb38cb4ba27b8cc6d0681cb86426"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2dd9d50d93cd951e714e7b560161fbe41dab65fa804479226f2da690418afb66"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4da87a48a35e3e24ed934c8e5983520772984222ade6c26eb412e109b22eb48e"
    sha256 cellar: :any,                 arm64_linux:       "ef18473d098d1a26fb77e5121ea30c27049b32b32e3c168fce49ac7f12c19778"
    sha256 cellar: :any,                 x86_64_linux:      "1b95db96ee31667e0f71f079d6314b5bbe425992965aca3ff2b150e3942e3282"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/cli")
    generate_completions_from_executable(bin/"rc", "completions", shells: [:bash, :zsh, :fish, :pwsh])
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/rc --version")
    assert_match "Alias 'test' configured successfully", shell_output("#{bin}/rc alias set --anonymous test http://localhost:9000")
    list = JSON.parse shell_output("#{bin}/rc alias list --json")
    assert_equal "test", list["aliases"][0]["name"]
    assert_equal "http://localhost:9000", list["aliases"][0]["endpoint"]
    assert_equal "anonymous", list["aliases"][0]["auth_mode"]
  end
end
