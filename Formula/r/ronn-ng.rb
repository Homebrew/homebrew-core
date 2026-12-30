class RonnNg < Formula
  desc "Build man pages from Markdown"
  homepage "https://github.com/apjanke/ronn-ng"
  url "https://github.com/apjanke/ronn-ng/archive/refs/tags/v0.10.1.tar.gz"
  sha256 "180f18015ce01be1d10c24e13414134363d56f9efb741fda460358bb67d96684"
  license "MIT"
  revision 3
  compatibility_version 1

  bottle do
    manifest_sha256 "91105065171e2aba4bc4c0b588016bcaffc5820cdf77366866cc2527437a2e49"
    sha256 cellar: :any, arm64_golden_gate: "a793ba973bdd7e40889e9afce4a1e9219bdf7a4015db8acebb92f7d31a0389d9"
    sha256 cellar: :any, arm64_tahoe:       "0aa36c0a37ccfa4c13baf909c31862a79025435c51a6093d8915285b7e6bdd2a"
    sha256 cellar: :any, arm64_sequoia:     "9786de39980c8a287ceba17a439070e25aaabab95d45526c590bc0ef6442e5ad"
    sha256 cellar: :any, arm64_linux:       "132b19d016ab3bca463be54afd82fb0a43267bac50b225e6fb0fe8ef41eebded"
    sha256 cellar: :any, x86_64_linux:      "a67b3eef2d16cd531d1894f21ea7879e9ccfbad212db1dc800f9410bf99683c3"
  end

  depends_on "ruby"
  depends_on "xz"

  uses_from_macos "libxml2"
  uses_from_macos "libxslt"

  on_linux do
    depends_on "pkgconf" => :build
    depends_on "zlib-ng-compat"
  end

  conflicts_with "ronn", because: "both install `ronn` binaries"

  deny_network_access!

  def fetch
    ENV["BUNDLE_PATH"] = ".bundle"

    system "bundle", "cache", "--no-install"
  end

  def install
    ENV["GEM_HOME"] = libexec

    system "bundle", "config", "set", "build.nokogiri", "--use-system-libraries"
    system "bundle", "install", "--local"
    system "gem", "build", "#{name}.gemspec"
    system "gem", "install", "--ignore-dependencies", "#{name}-#{version}.gem"

    bin.install libexec/"bin/ronn"
    bin.env_script_all_files(libexec/"bin", GEM_HOME: ENV["GEM_HOME"])

    bash_completion.install "completion/bash/ronn"
    zsh_completion.install "completion/zsh/_ronn"
    man1.install Dir["man/*.1"]
    man7.install Dir["man/*.7"]
  end

  test do
    (testpath/"test.ronn").write <<~MARKDOWN
      helloworld
      ==========

      Hello, world!
    MARKDOWN

    assert_match "Hello, world", shell_output("#{bin}/ronn --roff --pipe test.ronn")
  end
end
