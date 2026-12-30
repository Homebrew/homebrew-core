class Tokedex < Formula
  desc "Administrative CLI for self-hosted Tokedex LLM gateways"
  homepage "https://tokedex.artificialanalysis.ai/"
  url "https://registry.npmjs.org/@tokedex/cli/-/cli-0.1.14.tgz"
  sha256 "938cab8e15d64e100ca6dcf12ee187b2b557590888e26b91fd44c49622ae25aa"
  license "MIT"

  bottle do
    manifest_sha256 "588ba79df54be087430721b997926d2549f6ad8842d56cbdec453d47d83c2ba0"
    sha256 cellar: :any_skip_relocation, all: "6ea41b465d665775d459e9b1f3d36f59b9f623f1dbbf83ba015b1660690d8efc"
  end

  depends_on "node"

  deny_network_access!

  def fetch
    system "npm", "install", *std_npm_args(prefix: Dir.mktmpdir)
  end

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    %w[tdx tokedex].each do |cmd|
      generate_completions_from_executable(bin/cmd, "completion")
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/tdx --version")

    args = "--target-kind user --target-id brew --window month --dry-run --json"
    output = JSON.parse(shell_output("#{bin}/tdx budgets create --limit 5.00 #{args}"))
    request = output.dig("data", "preview", "request")
    assert_equal "create-budget", request["action"]
    assert_equal "5.00", request["limit"]

    output = shell_output("#{bin}/tdx budgets create --limit 0 #{args} 2>&1", 2)
    assert_match "Invalid value for --limit", output
  end
end
