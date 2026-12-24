class Eleventy < Formula
  desc "Simpler static site generator"
  homepage "https://www.11ty.dev"
  url "https://registry.npmjs.org/@11ty/eleventy/-/eleventy-3.2.0.tgz"
  sha256 "ef0b0236ae17b461a397f5c40a14a07bfa8c6c0c94f591589d8ed4fb4fe41fea"
  license "MIT"
  head "https://github.com/11ty/eleventy.git", branch: "main"

  bottle do
    manifest_sha256 "e70a2cdd04e2753939e04c008e2520ee604ad1135e88a5c0b7e3682308f8d8de"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f02e15084980c11ec300406f294a6b2eb63bcc4110558a036ef4b9995bd24ac7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f02e15084980c11ec300406f294a6b2eb63bcc4110558a036ef4b9995bd24ac7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f02e15084980c11ec300406f294a6b2eb63bcc4110558a036ef4b9995bd24ac7"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "046c7437fdacdac85801a69e59ec5f7b33bc434d17f4080fb98a2c78d5666e15"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "046c7437fdacdac85801a69e59ec5f7b33bc434d17f4080fb98a2c78d5666e15"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    node_modules = libexec/"lib/node_modules/@11ty/eleventy/node_modules"
    deuniversalize_machos node_modules/"fsevents/fsevents.node" if OS.mac?
  end

  test do
    (testpath/"README.md").write "# Hello from Homebrew\nThis is a test."
    system bin/"eleventy"
    assert_equal "<h1>Hello from Homebrew</h1>\n<p>This is a test.</p>\n",
                 (testpath/"_site/README/index.html").read
  end
end
