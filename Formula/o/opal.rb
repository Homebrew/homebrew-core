class Opal < Formula
  desc "Ruby to JavaScript transpiler"
  homepage "https://opalrb.com/"
  url "https://github.com/opal/opal.git",
      tag:      "v1.8.3",
      revision: "54a8bbbf582458b66ab3b52e68bbf2b73281751a"
  license "MIT"
  revision 1
  head "https://github.com/opal/opal.git", branch: "master"

  bottle do
    manifest_sha256 "8fac80f9dd71e274abe797279fe008c598f696ac7d882d60b12a9c35e5184813"
    sha256 cellar: :any, arm64_golden_gate: "5418a896a255bf61f135dc5bc828d34b9e7c9705077f1dbbc6b2478cd994499e"
    sha256 cellar: :any, arm64_tahoe:       "37a8bca74cdeb46c472c00dda5c998e3df1cc30ef990c0094416c7bedb7b12b8"
    sha256 cellar: :any, arm64_sequoia:     "d34d518a5275cae01a66289085e8a94514fefb62d5763eb3b7e221a6685b7c5d"
    sha256 cellar: :any, arm64_linux:       "5db307207b2c2b390f386433e8c673d066f131301dffd6f4910a6e17f08c32d4"
    sha256 cellar: :any, x86_64_linux:      "e22fb59ab167117cfce97a9a20273727ac8bcb5b6a7ba10f236c0bd17b1a797f"
  end

  depends_on "quickjs" => :test
  depends_on "ruby"

  # List with `gem install --explain opal --platform ruby -v #{version}`
  resource "racc" do
    url "https://rubygems.org/gems/racc-1.8.1.gem"
    sha256 "4a7f6929691dbec8b5209a0b373bc2614882b55fc5d2e447a21aaa691303d62f"
  end

  resource "ast" do
    url "https://rubygems.org/gems/ast-2.4.3.gem"
    sha256 "954615157c1d6a382bc27d690d973195e79db7f55e9765ac7c481c60bdb4d383"
  end

  resource "parser" do
    url "https://rubygems.org/gems/parser-3.3.11.1.gem"
    sha256 "d17ace7aabe3e72c3cc94043714be27cc6f852f104d81aa284c2281aecc65d54"
  end

  resource "base64" do
    url "https://rubygems.org/gems/base64-0.3.0.gem"
    sha256 "27337aeabad6ffae05c265c450490628ef3ebd4b67be58257393227588f5a97b"
  end

  deny_network_access!

  def install
    ENV["GEM_HOME"] = libexec

    resources.each do |r|
      system "gem", "install", r.cached_download, "--ignore-dependencies", "--no-document", "--install-dir", libexec
    end
    system "gem", "build", "#{name}.gemspec"
    system "gem", "install", "--ignore-dependencies", "#{name}-#{version}.gem"
    %w[opal opal-build opal-repl].each do |program|
      bin.install libexec/"bin/#{program}"
    end
    bin.env_script_all_files(libexec/"bin", GEM_HOME: ENV["GEM_HOME"])
  end

  test do
    (testpath/"test.rb").write "puts 'Hello world!'"
    assert_equal "Hello world!", shell_output("#{bin}/opal --runner quickjs test.rb").strip

    system bin/"opal", "--compile", "test.rb", "--output", "test.js"
    assert_equal "Hello world!", shell_output("#{formula_opt_bin("quickjs")}/qjs test.js").strip
  end
end
