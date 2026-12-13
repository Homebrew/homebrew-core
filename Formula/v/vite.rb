class Vite < Formula
  desc "Next generation frontend tooling. It's fast!"
  homepage "https://vitejs.dev/"
  url "https://registry.npmjs.org/vite/-/vite-8.4.2.tgz"
  sha256 "b5b11206a57709faf460c32d1819f8fb9fe88dd4099d407720a9ee2d7e821dfc"
  license "MIT"

  bottle do
    manifest_sha256 "544a52aeb26aba8e8b7fa4903d8d23388d0337934cfb7fdb217e0d0ea79e136a"
    sha256 cellar: :any,                 arm64_golden_gate: "7a6a1923e407e8d850ab1607a8ab78ba3457fe647bb2a431cc26a7dabd032d09"
    sha256 cellar: :any,                 arm64_tahoe:       "7a6a1923e407e8d850ab1607a8ab78ba3457fe647bb2a431cc26a7dabd032d09"
    sha256 cellar: :any,                 arm64_sequoia:     "7a6a1923e407e8d850ab1607a8ab78ba3457fe647bb2a431cc26a7dabd032d09"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b14a3f2a961be834379ecab07fc4852c3217cefd3120d0fc445747b7a1a05339"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "3cd7855a2105600a66936029956555d9bb04aefdcc0f9e21246f716cafd26245"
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
