class Vite < Formula
  desc "Next generation frontend tooling. It's fast!"
  homepage "https://vitejs.dev/"
  url "https://registry.npmjs.org/vite/-/vite-8.4.5.tgz"
  sha256 "6ebb6a09b2e7d8bd5e762a1b4ff2b55dac022dcb1eef1cbadb298299fedfff66"
  license "MIT"

  bottle do
    manifest_sha256 "0f1e2880e1f207573f649b1bb70f171026bf19a0442280c126cee4e9b1843104"
    sha256 cellar: :any,                 arm64_golden_gate: "286f75c9bc0a8f491dbc7d64942dda4dfc3b056dc3cda69cfe88b81a8def3153"
    sha256 cellar: :any,                 arm64_tahoe:       "286f75c9bc0a8f491dbc7d64942dda4dfc3b056dc3cda69cfe88b81a8def3153"
    sha256 cellar: :any,                 arm64_sequoia:     "286f75c9bc0a8f491dbc7d64942dda4dfc3b056dc3cda69cfe88b81a8def3153"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a32b2555aedcb09b37f73a5a4b410b0b128ecd2309ba71c96e67803f0da8cb67"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "8cfd88a2c0264303fb78b4ed82244fa38fcfe8f30ff127922b99743a651e7223"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    node_modules = libexec/"lib/node_modules/vite/node_modules"
    deuniversalize_machos node_modules/"fsevents/fsevents.node" if OS.mac?
  end

  test do
    output = shell_output("#{bin}/vite optimize --force")
    assert_match "Forced re-optimization of dependencies", output

    output = shell_output("#{bin}/vite optimize")
    assert_match "Hash is consistent. Skipping.", output

    assert_match version.to_s, shell_output("#{bin}/vite --version")
  end
end
