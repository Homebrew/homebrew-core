class MarpCli < Formula
  desc "Easily convert Marp Markdown files into static HTML/CSS, PDF, PPT and images"
  homepage "https://github.com/marp-team/marp-cli"
  url "https://registry.npmjs.org/@marp-team/marp-cli/-/marp-cli-4.5.2.tgz"
  sha256 "4a256ccf0155ebc28310338a1df298e308d0ff68998897bacdcd80cf689fd855"
  license "MIT"

  bottle do
    manifest_sha256 "355fa0bd5e39c6bc9f27ad18692a0a8672929dffce648960e9658b2b9f8a1258"
    sha256 cellar: :any, arm64_golden_gate: "ef04d43abfb1a8d9d996c3a340163bf4af5254abc700fff381a638e740767b76"
    sha256 cellar: :any, arm64_tahoe:       "ef04d43abfb1a8d9d996c3a340163bf4af5254abc700fff381a638e740767b76"
    sha256 cellar: :any, arm64_sequoia:     "ef04d43abfb1a8d9d996c3a340163bf4af5254abc700fff381a638e740767b76"
    sha256 cellar: :any, arm64_linux:       "080a9cb1caa3d535d470e360dd1e2db2c0fb7338c4a81aca7058ebfc3ee92eba"
    sha256 cellar: :any, x86_64_linux:      "629a1752d7905c40beeeec6b6435826b12d1420b79ec040926dab41e5d3c07e7"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    # Remove incompatible pre-built binaries
    os = OS.kernel_name.downcase
    arch = Hardware::CPU.intel? ? "x64" : Hardware::CPU.arch.to_s
    node_modules = libexec/"lib/node_modules/@marp-team/marp-cli/node_modules"
    node_modules.glob("bare-{buffer,fs,os,path,url}/prebuilds/*")
                .each { |dir| rm_r(dir) if dir.basename.to_s != "#{os}-#{arch}" }
  end

  test do
    (testpath/"deck.md").write <<~MARKDOWN
      ---
      theme: uncover
      ---

      # Hello, Homebrew!

      ---

      <!-- backgroundColor: blue -->

      # <!--fit--> :+1:
    MARKDOWN

    system bin/"marp", testpath/"deck.md", "-o", testpath/"deck.html"
    assert_path_exists testpath/"deck.html"
    content = (testpath/"deck.html").read
    assert_match "theme:uncover", content
    assert_match '<h1 id="hello-homebrew">Hello, Homebrew!</h1>', content
    assert_match "background-color:blue", content
    assert_match "👍", content
  end
end
