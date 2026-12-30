class Minify < Formula
  desc "Minifier for HTML, CSS, JS, JSON, SVG, and XML"
  homepage "https://go.tacodewolff.nl/minify"
  url "https://github.com/tdewolff/minify/archive/refs/tags/v2.25.1.tar.gz"
  sha256 "990df92b60cc7587342587829fff925fdc836063f93b89b78d3d18443cd468bf"
  license "MIT"
  head "https://github.com/tdewolff/minify.git", branch: "master"

  bottle do
    manifest_sha256 "9a17c4cfec71ad2aa613e6fbacf69febd83a6166f7b9ac959cc2d371e7a409c0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "82372b225810dda54aadb6ef522f445533fbffce445d83bae40bdf401fe39542"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "82372b225810dda54aadb6ef522f445533fbffce445d83bae40bdf401fe39542"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "82372b225810dda54aadb6ef522f445533fbffce445d83bae40bdf401fe39542"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "874c1ecfe95cd35b56b6b1b934bc68978f5af99a2b8de30be542da416458e9e4"
    sha256 cellar: :any,                 x86_64_linux:      "aad248ffa8881a66c167f3e41dca26d2364e2fa19eab92dbaded3633e9e8b3a9"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.Version=#{version}"), "./cmd/minify"
    bash_completion.install "cmd/minify/bash_completion"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/minify --version")

    (testpath/"test.html").write <<~HTML
      <div>
        <div>test1</div>
        <div>test2</div>
      </div>
    HTML
    assert_equal "<div><div>test1</div><div>test2</div></div>", shell_output("#{bin}/minify test.html")
  end
end
