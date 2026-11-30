class Wrangler < Formula
  desc "CLI tool for Cloudflare Workers"
  homepage "https://developers.cloudflare.com/workers/"
  url "https://registry.npmjs.org/wrangler/-/wrangler-4.169.1.tgz"
  sha256 "93107daf49419d6522698b929bb114f4ed167c34d4ce456b91d2aec10532e6bb"
  license any_of: ["Apache-2.0", "MIT"]

  bottle do
    manifest_sha256 "f762752cb43b777a8a70dd9b6271f33ffe1883f883ae27900715ceb4a2ac7245"
    sha256 cellar: :any, arm64_golden_gate: "a6876a2a1c8a3394a0494d8c4fe6708d3e4b80760a74c5724c8b332c72a1ce81"
    sha256 cellar: :any, arm64_tahoe:       "a6876a2a1c8a3394a0494d8c4fe6708d3e4b80760a74c5724c8b332c72a1ce81"
    sha256 cellar: :any, arm64_sequoia:     "a6876a2a1c8a3394a0494d8c4fe6708d3e4b80760a74c5724c8b332c72a1ce81"
    sha256 cellar: :any, arm64_linux:       "da7e33cc56aa4b5bab7438ca427ae4ac00429922558d8a875c7914e2f7fd1418"
    sha256 cellar: :any, x86_64_linux:      "b534196798dd3e9e8c47e6b13668c7a2778889ec84c58863437f93e200528767"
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
