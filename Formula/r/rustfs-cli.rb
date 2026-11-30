class RustfsCli < Formula
  desc "S3-compatible command-line client written in Rust"
  homepage "https://github.com/rustfs/cli"
  url "https://github.com/rustfs/cli/archive/refs/tags/v0.1.38.tar.gz"
  sha256 "4ea2da587f809e9ba5076c0a3c3683306dd4d4799072a4d693a184bfa29d3916"
  license "Apache-2.0"
  head "https://github.com/rustfs/cli.git", branch: "main"

  bottle do
    manifest_sha256 "b9c34eebcec184f6b5024ba6d28eacb1fa898b7be5bd45f9b37154c6aeb6d6d4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0c57d2e7ba70b248e5b3d0d55f657a5303fde69f85103426228796c4ea08e5b1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f9b2c650ae3669c01845c56c4f68a9e4568c5b4a0be910a6f97ab61a5a2046c6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "665ab37ffb1658b4561f14d6404ad5cc232f479947d4cc8ea4496188deacfc57"
    sha256 cellar: :any,                 arm64_linux:       "af08007ea22b8c5094e1d7ceb22ffa83fb8ede036636585f01e4a88ed2be409c"
    sha256 cellar: :any,                 x86_64_linux:      "9b688d90c5b1d60d4b190147af642c0c4f307d5dc7ef5a17a77c205861e02797"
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
