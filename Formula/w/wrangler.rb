class Wrangler < Formula
  desc "CLI tool for Cloudflare Workers"
  homepage "https://developers.cloudflare.com/workers/"
  url "https://registry.npmjs.org/wrangler/-/wrangler-4.171.0.tgz"
  sha256 "46a4bb495bde814b0fdd6ee0c3d725311c00a147b38ba7948f8098cedb71311c"
  license any_of: ["Apache-2.0", "MIT"]

  bottle do
    manifest_sha256 "36aff201d9bcafa7c23576728a139218a11a458e8a46f6e045b4ab8225a05ecf"
    sha256 cellar: :any, arm64_golden_gate: "eec9bade64b8a277c84c87a42b4976f021a8c37e55e207570f6e5bc31a82646a"
    sha256 cellar: :any, arm64_tahoe:       "eec9bade64b8a277c84c87a42b4976f021a8c37e55e207570f6e5bc31a82646a"
    sha256 cellar: :any, arm64_sequoia:     "eec9bade64b8a277c84c87a42b4976f021a8c37e55e207570f6e5bc31a82646a"
    sha256 cellar: :any, arm64_linux:       "80252f38b78398f8e8b90a5ed25e692b54df6225a3a1c441992dd07e36dcded3"
    sha256 cellar: :any, x86_64_linux:      "083c72477fb57549ec7a6aad9280d9e5768051ed12572a34960acf10f643f484"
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
