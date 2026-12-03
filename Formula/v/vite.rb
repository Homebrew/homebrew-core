class Vite < Formula
  desc "Next generation frontend tooling. It's fast!"
  homepage "https://vitejs.dev/"
  url "https://registry.npmjs.org/vite/-/vite-8.4.1.tgz"
  sha256 "1a7ff4fa1510ecd20b79749ec72566ff2f3e2f83c2c139235f6861ab139be430"
  license "MIT"

  bottle do
    manifest_sha256 "28ac32b9bdb5e7604ae537217af67943d87b687b0e2e45a9e6a2ae14eaa329f0"
    sha256 cellar: :any,                 arm64_golden_gate: "d4a9aea74bfff2d56ae3c1737e02c70e79852eeab96dcc7ffb6b4f50caa91ec5"
    sha256 cellar: :any,                 arm64_tahoe:       "d4a9aea74bfff2d56ae3c1737e02c70e79852eeab96dcc7ffb6b4f50caa91ec5"
    sha256 cellar: :any,                 arm64_sequoia:     "d4a9aea74bfff2d56ae3c1737e02c70e79852eeab96dcc7ffb6b4f50caa91ec5"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "20ddb91cc26e045447d3d272c20bd2a70290b8fca8c4e6451bfb3db7547bf98a"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "7cf51ee7e0665d7fafe1e346580589682a07fc0f493d5906c86735db11bcdac8"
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
