class Mdless < Formula
  desc "Provides a formatted and highlighted view of Markdown files in Terminal"
  homepage "https://github.com/ttscoff/mdless"
  url "https://github.com/ttscoff/mdless/archive/refs/tags/2.1.72.tar.gz"
  sha256 "508cf7632c158abcaa85cd22f7cbee3119e3624a436ded8ac4a0f4fd8ebb9df7"
  license "MIT"
  revision 1

  bottle do
    manifest_sha256 "bdbf6b843ba38cfb6cfeff63c8977d15409a40fdc6df1831ed9f8ff997edf7a6"
    sha256 cellar: :any, arm64_golden_gate: "b7c42d8eaef3e1546d8550cd82124441d0ff7ea122d9f4121f72a76bb8397d4c"
    sha256 cellar: :any, arm64_tahoe:       "7b341625ee188aa2ada2a84645a60fbc6a8bcec0be67e0473edc2d59a1cd8ec4"
    sha256 cellar: :any, arm64_sequoia:     "48a5c1b89b0073c41b53d61e80da4aae1f93361c1088f13a3cd33bff6dacf725"
    sha256 cellar: :any, arm64_linux:       "9282b82e8860681232a7f0720f55e07068aa2be748b44bf5e453c0813436d9e7"
    sha256 cellar: :any, x86_64_linux:      "73f30c7e581a01415bc6ef487e3c2e544c4320f0bc3cc05a858f4eabca60f30b"
  end

  depends_on "ruby"

  # List with `gem install --explain mdless --platform ruby -v #{version}`
  resource "tty-which" do
    url "https://rubygems.org/gems/tty-which-0.5.0.gem"
    sha256 "5824055f0d6744c97e7c4426544f01d519c40d1806ef2ef47d9854477993f466"
  end

  resource "tty-cursor" do
    url "https://rubygems.org/gems/tty-cursor-0.7.1.gem"
    sha256 "79534185e6a777888d88628b14b6a1fdf5154a603f285f80b1753e1908e0bf48"
  end

  resource "tty-spinner" do
    url "https://rubygems.org/gems/tty-spinner-0.9.3.gem"
    sha256 "0e036f047b4ffb61f2aa45f5a770ec00b4d04130531558a94bfc5b192b570542"
  end

  resource "tty-screen" do
    url "https://rubygems.org/gems/tty-screen-0.8.2.gem"
    sha256 "c090652115beae764336c28802d633f204fb84da93c6a968aa5d8e319e819b50"
  end

  resource "rouge" do
    url "https://rubygems.org/gems/rouge-4.7.0.gem"
    sha256 "dba5896715c0325c362e895460a6d350803dbf6427454f49a47500f3193ea739"
  end

  resource "redcarpet" do
    url "https://rubygems.org/gems/redcarpet-3.6.1.gem"
    sha256 "d444910e6aa55480c6bcdc0cdb057626e8a32c054c29e793fa642ba2f155f445"
  end

  resource "logger" do
    url "https://rubygems.org/gems/logger-1.7.0.gem"
    sha256 "196edec7cc44b66cfb40f9755ce11b392f21f7967696af15d274dde7edff0203"
  end

  deny_network_access!

  def install
    ENV["GEM_HOME"] = libexec

    resources.each do |r|
      system "gem", "install", r.cached_download, "--ignore-dependencies", "--no-document", "--install-dir", libexec
    end
    system "gem", "build", "#{name}.gemspec"
    system "gem", "install", "--ignore-dependencies", "#{name}-#{version}.gem"
    bin.install libexec/"bin/#{name}"
    bin.env_script_all_files(libexec/"bin", GEM_HOME: ENV["GEM_HOME"])
  end

  test do
    assert_match "mdless #{version}", shell_output("#{bin}/mdless --version")
    (testpath/"test.md").write <<~MARKDOWN
      # title first level
      ## title second level
    MARKDOWN
    out = shell_output("#{bin}/mdless --no-color -P test.md")
    assert_match "title first level", out
    assert_match "title second level", out
  end
end
