class Ronn < Formula
  desc "Builds manuals - the opposite of roff"
  homepage "https://rtomayko.github.io/ronn/"
  url "https://github.com/rtomayko/ronn/archive/refs/tags/0.7.3.tar.gz"
  sha256 "808aa6668f636ce03abba99c53c2005cef559a5099f6b40bf2c7aad8e273acb4"
  license "MIT"
  revision 6
  compatibility_version 1

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    rebuild 1
    manifest_sha256 "27f7b4d2234f120abf765275b0083bcb4402f4f1e188df5a3d6c7d35e79db7ee"
    sha256 cellar: :any, arm64_golden_gate: "7bbbc25fd93a9db62d4c4ec18214794af9a813a1e9eaa857615a731386ac8504"
    sha256 cellar: :any, arm64_tahoe:       "df8bdc402191fd97f7d91350424ab9fc2c8a7bc76edd431346994414c0772cd2"
    sha256 cellar: :any, arm64_sequoia:     "e77cc877f74108f8a1e5d86e0ce31e9523957899e43d24df9bea38d287116798"
    sha256 cellar: :any, arm64_linux:       "7c1ce8633ba715d883ede2bcc5dc3a1914b361edc4ea7775e8622718e32c6582"
    sha256 cellar: :any, x86_64_linux:      "1dbe9a83a670cdd3485e188a52a7a09a743939b22a642834811ce630cf3385b3"
  end

  depends_on "groff" => :test
  depends_on "ruby@4.0" # hpricot does not build with Ruby 4.1

  on_linux do
    depends_on "util-linux" => :test # for `col`
  end

  conflicts_with "ronn-ng", because: "both install `ronn` binaries"

  # List with `gem install --cooldown 1 --explain ronn -v #{version}"
  resource "hpricot" do
    url "https://github.com/hpricot/hpricot/archive/refs/tags/0.8.6.tar.gz"
    sha256 "792f63cebe2f2b02058974755b4c8a3aef52e5daf37f779a34885d5ff2876017"

    # Apply FreeBSD patch. Upstream is unmaintained for both hpricot and ronn.
    patch :p0 do
      url "https://raw.githubusercontent.com/freebsd/freebsd-ports/5a61c2c8ba854fc5131d45f84e9d84f484631989/www/rubygem-hpricot/files/patch-clang16"
      sha256 "2d5851223417506ffd5642c5c19f42112668fa6b5a42fb124256f497023bcd33"
      type :unofficial
    end
  end

  resource "mustache" do
    url "https://rubygems.org/downloads/mustache-1.1.3.gem"
    sha256 "75bdfeaa17e4af168fae2c262867b2992087aef39d8580965cb90d37a7d093c2"
  end

  resource "rdiscount" do
    url "https://rubygems.org/downloads/rdiscount-2.2.7.5.gem"
    sha256 "acbb9e004c15657800b928aff6bc6d32d87ffd4cdf978fbf95af845c03f1742f"
  end

  # Fixes "undefined method 'has_rdoc=' for an instance of Gem::Specification"
  # Gemspec was last updated in 2010 and uses deprecated syntax
  # Accept the array `template_path` returned by mustache 1.1.3 and later
  patch :DATA

  deny_network_access!

  def install
    ENV["GEM_HOME"] = libexec

    resources.each do |r|
      gem = if r.name == "hpricot"
        r.stage do
          inreplace "#{r.name}.gemspec", /^\s*s\.has_rdoc = true\n/, ""
          system "gem", "build", "#{r.name}.gemspec"
          buildpath.install "#{r.name}-#{r.version}.gem"
        end
        buildpath/"#{r.name}-#{r.version}.gem"
      else
        r.cached_download
      end
      system "gem", "install", gem, "--ignore-dependencies", "--no-document", "--install-dir", libexec
    end
    system "gem", "build", "#{name}.gemspec"
    system "gem", "install", "--ignore-dependencies", "#{name}-#{version}.gem"

    bin.install libexec/"bin/#{name}"
    bin.env_script_all_files(libexec/"bin", GEM_HOME: ENV["GEM_HOME"])
    man1.install "man/ronn.1"
    man7.install "man/ronn-format.7"
  end

  test do
    (testpath/"test.ronn").write <<~MARKDOWN
      simple(7) -- a simple ronn example
      ==================================

      This document is created by ronn.
    MARKDOWN
    system bin/"ronn", "--date", "1970-01-01", "test.ronn"
    rendered = pipe_output("col -bx", shell_output("groff -t -man -Tascii -P -c test.7"))
    assert_match "SIMPLE(7)", rendered
    assert_match "simple - a simple ronn example", rendered
    assert_match "This document is created by ronn.", rendered
    assert_match "January 1970", rendered
  end
end

__END__
diff --git a/ronn.gemspec b/ronn.gemspec
index 973a9b6..5708a9a 100644
--- a/ronn.gemspec
+++ b/ronn.gemspec
@@ -89,7 +89,6 @@ Gem::Specification.new do |s|
   s.add_dependency 'rdiscount',   '>= 1.5.8'
   s.add_dependency 'mustache',    '>= 0.7.0'

-  s.has_rdoc = true
   s.rdoc_options = ["--line-numbers", "--inline-source", "--title", "Ronn"]
   s.require_paths = %w[lib]
   s.rubygems_version = '1.1.1'
diff --git a/lib/ronn/template.rb b/lib/ronn/template.rb
--- a/lib/ronn/template.rb
+++ b/lib/ronn/template.rb
@@ -7,5 +7,5 @@ module Ronn
 
     def initialize(document, style_path=ENV['RONN_STYLE'].to_s.split(':'))
       @document = document
-      @style_path = style_path + [Template.template_path]
+      @style_path = style_path + Array(Template.template_path)
     end
