class Eleventy < Formula
  desc "Simpler static site generator"
  homepage "https://www.11ty.dev"
  url "https://registry.npmjs.org/@11ty/eleventy/-/eleventy-3.2.0.tgz"
  sha256 "ef0b0236ae17b461a397f5c40a14a07bfa8c6c0c94f591589d8ed4fb4fe41fea"
  license "MIT"
  head "https://github.com/11ty/eleventy.git", branch: "main"

  bottle do
    manifest_sha256 "c6ad1f46b1278e06b1b3f03fa0f01cf253f77ea75653bb34e5430453c22cf02f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b20b9153236e137cef6fe5fff59dd232ca8003d1e0077ccbc49cf7b902299bda"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b20b9153236e137cef6fe5fff59dd232ca8003d1e0077ccbc49cf7b902299bda"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b20b9153236e137cef6fe5fff59dd232ca8003d1e0077ccbc49cf7b902299bda"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "81bbdef21bfa2daf521a69addb0f95ef7ebb96a266e95e180c7c032e2517560f"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "81bbdef21bfa2daf521a69addb0f95ef7ebb96a266e95e180c7c032e2517560f"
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
