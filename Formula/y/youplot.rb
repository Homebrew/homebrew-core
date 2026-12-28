class Youplot < Formula
  desc "Command-line tool that draw plots on the terminal"
  homepage "https://github.com/red-data-tools/YouPlot/"
  url "https://github.com/red-data-tools/YouPlot/archive/refs/tags/v0.5.1.tar.gz"
  sha256 "fc03eb077f77405d4a9a834b1f5ab526a67ab3dc57e37684a10b3a971ca21397"
  license "MIT"
  revision 1

  bottle do
    manifest_sha256 "37818e4c68fc9f34a353a20006960263eec89b64d20cec9e257d4b94fab41d06"
    sha256 cellar: :any, arm64_golden_gate: "f49c2f1b4061e5bd85c0c5a770442abbd726aab248ca178d16e6acce3d47882a"
    sha256 cellar: :any, arm64_tahoe:       "63e239994b87af2456b4bb9b922b2abdf2a2995580a8ea95c28c8c3b7e63df6b"
    sha256 cellar: :any, arm64_sequoia:     "dbbc4dfd6c02ff3d47f9cf0a7224bd4f9308758c6a80e33af58f316d938278c6"
    sha256 cellar: :any, arm64_linux:       "3e56d7766fd50706ded5d16eb459968954c25163e9193cc222c16f7debb3519f"
    sha256 cellar: :any, x86_64_linux:      "55b1ac5e305535803500babe6fe79c01095da37a56411d960946860d4f4d5959"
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
