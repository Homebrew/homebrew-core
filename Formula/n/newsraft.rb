class Newsraft < Formula
  desc "Terminal feed reader"
  homepage "https://codeberg.org/newsraft/newsraft"
  url "https://codeberg.org/newsraft/newsraft/archive/newsraft-0.38.tar.gz"
  sha256 "60da202448e104687c429a6d7b227ec7d038f7b906001dda594c78847efcc378"
  license "ISC"

  bottle do
    rebuild 1
    manifest_sha256 "409877e6d38e797ef43383b5109f92efe712b2945e1a0738febf0878015e3b04"
    sha256 cellar: :any, arm64_golden_gate: "439f6a32b802e819a793c6527b696a8b6acea958f375d6965a28f2ff3f9b81b9"
    sha256 cellar: :any, arm64_tahoe:       "50a1d1e0a9b550eacc3217e18b09ce3bbadd8f79b287dd4bd3a1a6b6662e71a2"
    sha256 cellar: :any, arm64_sequoia:     "e6ea6e3ff50c294750d26c43eeec6f53249f69ef66923c27dcf38fc83e7cfa90"
    sha256 cellar: :any, arm64_linux:       "acac3d159d460d70e9e0fdf7f221641caecf70fb54f31a44033a8eff38d94c9f"
    sha256 cellar: :any, x86_64_linux:      "6d9a9449e232052f208023ace8c7830f6bf60b3330bd3f121fce0b24d2b25700"
  end

  depends_on "gumbo-parser"

  uses_from_macos "curl"
  uses_from_macos "expat"
  uses_from_macos "sqlite"

  deny_network_access!

  def install
    system "make"
    system "make", "install", "PREFIX=#{prefix}"
  end

  test do
    ENV["LANG"] = "en_US.UTF-8"
    ENV["LC_ALL"] = "en_US.UTF-8"

    assert_match version.to_s, shell_output("#{bin}/newsraft -v 2>&1")

    system "#{bin}/newsraft -l test 2>&1 || :"
    assert_match "[INFO] Okay... Here we go", File.read("test")

    (testpath/"feeds").write <<~BASH
      $(echo '{"items":[{"date_modified":"2000-01-01T00:00:00"}]}')
    BASH
    system bin/"newsraft", "-f", "feeds", "-d", ":memory:", "-e", "reload-all"
  end
end
