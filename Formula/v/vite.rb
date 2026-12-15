class Vite < Formula
  desc "Next generation frontend tooling. It's fast!"
  homepage "https://vitejs.dev/"
  url "https://registry.npmjs.org/vite/-/vite-8.4.3.tgz"
  sha256 "6e6a016b5b03efa2157f2510b365208cbe6bcc2edde05c160ba2f087bc66ca18"
  license "MIT"

  bottle do
    manifest_sha256 "1ecd041755ec5216c2d1b7af0c015d99edbd22245d724451f455bd7ed8e96f62"
    sha256 cellar: :any,                 arm64_golden_gate: "1ec4d9f872a5fc2d9c01b2517501160659e30f0abd66a1e9c7450b7dba0130d1"
    sha256 cellar: :any,                 arm64_tahoe:       "1ec4d9f872a5fc2d9c01b2517501160659e30f0abd66a1e9c7450b7dba0130d1"
    sha256 cellar: :any,                 arm64_sequoia:     "1ec4d9f872a5fc2d9c01b2517501160659e30f0abd66a1e9c7450b7dba0130d1"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "42530a66014f88415fe27e9da2f287dbda4415d6026515a85c4bdb44a4b8472b"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "dede735169a2e108a0a826652c98ae699abee4672e10e9bfa1dd09495396d2d4"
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
