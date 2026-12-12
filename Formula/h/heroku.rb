class Heroku < Formula
  desc "CLI for Heroku"
  homepage "https://www.npmjs.com/package/heroku/"
  url "https://registry.npmjs.org/heroku/-/heroku-11.15.0.tgz"
  sha256 "254fb5fc95d082112eb04d29565ff832f09b825933ab3e67fb97b6ee616f8cc8"
  license "ISC"

  bottle do
    manifest_sha256 "ca6fea9fcb172a0a0b5fa1202293c9a66435076ebe1aceda63d1d5dfc57795e3"
    sha256 cellar: :any, arm64_golden_gate: "e17560a7bcae99ad44a5701f681383bc98ccdc1162ed6c2e4d596b3b2a69cc15"
    sha256 cellar: :any, arm64_tahoe:       "e17560a7bcae99ad44a5701f681383bc98ccdc1162ed6c2e4d596b3b2a69cc15"
    sha256 cellar: :any, arm64_sequoia:     "e17560a7bcae99ad44a5701f681383bc98ccdc1162ed6c2e4d596b3b2a69cc15"
    sha256 cellar: :any, arm64_linux:       "c8a869c3cdbcaaca645af0304daab7a4c81e3c3d171736f4d31b251c8248c412"
    sha256 cellar: :any, x86_64_linux:      "f31d580756978942855ce640eb0c33d38b2188d5c47045d8dcc6636f9b7f960a"
  end

  depends_on "node"

  on_macos do
    depends_on "terminal-notifier"
  end

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    node_modules = libexec/"lib/node_modules/heroku/node_modules"

    os = OS.kernel_name.downcase
    arch = Hardware::CPU.intel? ? "x64" : Hardware::CPU.arch.to_s
    node_modules.glob("{bare-buffer,bare-fs,bare-path,bare-os,bare-url}/prebuilds/*")
                .each { |dir| rm_r(dir) if dir.basename.to_s != "#{os}-#{arch}" }

    # Replace universal binaries with their native slices.
    deuniversalize_machos
  end

  test do
    assert_match "Error: not logged in", shell_output("#{bin}/heroku auth:whoami 2>&1", 100)
  end
end
