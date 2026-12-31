class Tokedex < Formula
  desc "Administrative CLI for self-hosted Tokedex LLM gateways"
  homepage "https://tokedex.artificialanalysis.ai/"
  url "https://registry.npmjs.org/@tokedex/cli/-/cli-0.1.15.tgz"
  sha256 "29ebc35bcb84fea6c1ef49a69b47cf15608c0b31f458cf09b384ca75c24a8f0b"
  license "MIT"

  bottle do
    manifest_sha256 "d211d579b7cf5f46b85aac529fc5853555329eb8f6a56acf6b61a06b664ba64f"
    sha256 cellar: :any_skip_relocation, all: "93a487c94d7f567c1b2c1a9bb646c9f9a88e777ea2d62e75bc3b41d77ef0a85e"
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
