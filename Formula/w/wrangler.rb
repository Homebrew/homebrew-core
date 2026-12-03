class Wrangler < Formula
  desc "CLI tool for Cloudflare Workers"
  homepage "https://developers.cloudflare.com/workers/"
  url "https://registry.npmjs.org/wrangler/-/wrangler-4.170.0.tgz"
  sha256 "9b2b6c2db57390b1793d0a70512601a1a24746ca44069283e3c85641c9cd23b1"
  license any_of: ["Apache-2.0", "MIT"]

  bottle do
    manifest_sha256 "511a6bab91593bd170e57d0ace6edb09ca5a9959be77a6a8acd4ecb95fac07af"
    sha256 cellar: :any, arm64_golden_gate: "3f3e590e818b6caded8c3d80ed963d87f679ab0a27113f5ba19cf4f3a7b95cae"
    sha256 cellar: :any, arm64_tahoe:       "3f3e590e818b6caded8c3d80ed963d87f679ab0a27113f5ba19cf4f3a7b95cae"
    sha256 cellar: :any, arm64_sequoia:     "3f3e590e818b6caded8c3d80ed963d87f679ab0a27113f5ba19cf4f3a7b95cae"
    sha256 cellar: :any, arm64_linux:       "52202c86c41a6ee0f62b618d2ad4eb7a61194c1b1619909198c3c07448815bd0"
    sha256 cellar: :any, x86_64_linux:      "3435b1fee314bf2c2a4db10f5859f24ef64504fd4c088c03f585dff826cb2a6d"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink Dir["#{libexec}/bin/wrangler*"]

    node_modules = libexec/"lib/node_modules/wrangler/node_modules"
    deuniversalize_machos node_modules/"fsevents/fsevents.node" if OS.mac?

    generate_completions_from_executable(bin/"wrangler", "complete", shells: [:bash, :zsh, :fish, :pwsh])
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/wrangler -v")
    assert_match "Required Worker name missing", shell_output("#{bin}/wrangler secret list 2>&1", 1)
  end
end
