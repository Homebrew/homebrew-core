class RustfsCli < Formula
  desc "S3-compatible command-line client written in Rust"
  homepage "https://github.com/rustfs/cli"
  url "https://github.com/rustfs/cli/archive/refs/tags/v0.1.38.tar.gz"
  sha256 "4ea2da587f809e9ba5076c0a3c3683306dd4d4799072a4d693a184bfa29d3916"
  license "Apache-2.0"
  head "https://github.com/rustfs/cli.git", branch: "main"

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
