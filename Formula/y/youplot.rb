class Youplot < Formula
  desc "Command-line tool that draw plots on the terminal"
  homepage "https://github.com/red-data-tools/YouPlot/"
  url "https://github.com/red-data-tools/YouPlot/archive/refs/tags/v0.5.1.tar.gz"
  sha256 "fc03eb077f77405d4a9a834b1f5ab526a67ab3dc57e37684a10b3a971ca21397"
  license "MIT"
  revision 1

  bottle do
    manifest_sha256 "a1ce9eac02edbe97c874c86860a8a223d2f870ed2bfd41faf4a0cfea7f1897c3"
    sha256 cellar: :any, arm64_golden_gate: "64bdc6201e3e1ba7b38fa7330daea02355e167e0ee36fe25ce98bd2e6e400f40"
    sha256 cellar: :any, arm64_tahoe:       "0e6afd60b58e9b52171bd7006bebbfa0a811b0c105d61bb4798f4481c4745d79"
    sha256 cellar: :any, arm64_sequoia:     "ba0061a02d1e4b42dc8772f108c162c911a74a408158722bd94690685f56f596"
    sha256 cellar: :any, arm64_linux:       "39d1ee5382f1d53b6d09d69ddaea41d24805f34a75310bf132f0ae1d8563813e"
    sha256 cellar: :any, x86_64_linux:      "0d74ede745e7553bf24ade44757368d556f8c7358ee15c0fdcec67b01fe911e0"
  end

  depends_on "ruby"

  resource "enumerable-statistics" do
    url "https://rubygems.org/downloads/enumerable-statistics-2.0.9.gem"
    sha256 "9d92f049489b6ad794789814250e8a40e40e5aa6fc742bc7c6192e1ac52cbe3c"
  end

  resource "unicode_plot" do
    url "https://rubygems.org/downloads/unicode_plot-0.0.5.gem"
    sha256 "91ce6237bca67a3b969655accef91024c78ec6aad470fcddeb29b81f7f78f73b"
  end

  resource "csv" do
    url "https://rubygems.org/downloads/csv-3.3.5.gem"
    sha256 "6e5134ac3383ef728b7f02725d9872934f523cb40b961479f69cf3afa6c8e73f"
  end

  deny_network_access!

  def install
    ENV["GEM_HOME"] = libexec
    resources.each do |r|
      system "gem", "install", r.cached_download, "--ignore-dependencies",
             "--no-document", "--install-dir", libexec
    end
    system "gem", "build", "youplot.gemspec"
    system "gem", "install", "--ignore-dependencies", "youplot-#{version}.gem"
    bin.install libexec/"bin/youplot", libexec/"bin/uplot"
    bin.env_script_all_files(libexec/"bin", GEM_HOME: ENV["GEM_HOME"])
  end

  test do
    (testpath/"test.csv").write <<~CSV
      A,20
      B,30
      C,40
      D,50
    CSV
    expected_output = [
      "     ┌          ┐ ",
      "   A ┤■■ 20       ",
      "   B ┤■■■■ 30     ",
      "   C ┤■■■■■ 40    ",
      "   D ┤■■■■■■ 50   ",
      "     └          ┘ ",
      "",
    ].join("\n")
    output_youplot = shell_output("#{bin}/youplot bar -o -w 10 -d, #{testpath}/test.csv")
    assert_equal expected_output, output_youplot
    output_uplot = shell_output("#{bin}/youplot bar -o -w 10 -d, #{testpath}/test.csv")
    assert_equal expected_output, output_uplot
  end
end
