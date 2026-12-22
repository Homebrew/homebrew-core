class Tokedex < Formula
  desc "Administrative CLI for self-hosted Tokedex LLM gateways"
  homepage "https://tokedex.artificialanalysis.ai/"
  url "https://registry.npmjs.org/@tokedex/cli/-/cli-0.1.12.tgz"
  sha256 "60082d48d49932ddd7d30754016d9d96bfc30b2490e8baab79cf9b61a36bf2ce"
  license "MIT"

  bottle do
    manifest_sha256 "b3078db42bb7459f827487b3b7c6d2a0028682c1db5c548abcbf3421569a4969"
    sha256 cellar: :any_skip_relocation, all: "4ba13f821f374cf205065e63f0fab266c8494b727a8e07fae08baab5d54a75a9"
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
