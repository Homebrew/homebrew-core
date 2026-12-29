class Licensed < Formula
  desc "Cache and verify the licenses of dependencies"
  homepage "https://github.com/licensee/licensed"
  url "https://github.com/licensee/licensed.git",
      tag:      "v5.1.0",
      revision: "5cefad36349e5798ab0e4e33551907ff999ccbaa"
  license "MIT"
  revision 1

  bottle do
    manifest_sha256 "e905af3706e57cc7ca3d71aefb96984241df712dcc7c352f22e00e976d8f199b"
    sha256 cellar: :any, arm64_golden_gate: "4d8d632fb298e488a27c88dcb667d02bc10bdb5a5bb93ff45429d1f7fe0cf260"
    sha256 cellar: :any, arm64_tahoe:       "6d7f4cd9ccafe55a49c91757b9ff385bf9e93fa0e4ba03797242d88bea46bca7"
    sha256 cellar: :any, arm64_sequoia:     "628a67f1b20ddb26558a03794316fcb8f997d7647731bfeb8577c02c3a230a20"
    sha256 cellar: :any, arm64_linux:       "e88fed8aadbf06614fcebe043f89ae4b4b6fd03d221c533f1b96508ff2692b8e"
    sha256 cellar: :any, x86_64_linux:      "a57d5ec67df83e65e79d07c78f55a12c3a7b9a243573c011072e8e0c1cee2a28"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "libgit2"
  depends_on "ruby"

  uses_from_macos "libxml2"
  uses_from_macos "libxslt"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    ENV["BUNDLE_PATH"] = ".bundle"

    # Locked rugged 1.9.0 cannot detect libgit2 1.9; remove once upstream updates Gemfile.lock
    inreplace "Gemfile.lock", "rugged (1.9.0)", "rugged (1.9.6)"

    system "bundle", "cache", "--no-install"
  end

  def install
    ENV["GEM_HOME"] = libexec

    system "bundle", "config", "set", "build.nokogiri", "--use-system-libraries"
    system "bundle", "config", "set", "build.rugged", "--use-system-libraries"
    system "bundle", "install", "--local"
    system "gem", "build", "#{name}.gemspec"
    system "gem", "install", "--ignore-dependencies", "#{name}-#{version}.gem"

    bin.install libexec/"bin/#{name}"
    bin.env_script_all_files(libexec/"bin", GEM_HOME: ENV["GEM_HOME"])
  end

  test do
    assert_equal version.to_s, shell_output("#{bin}/licensed version").strip

    (testpath/"Gemfile").write <<~RUBY
      source 'https://rubygems.org'
      gem 'licensed', '#{version}'
    RUBY

    (testpath/".licensed.yml").write <<~YAML
      name: 'test'
      allowed:
        - mit
    YAML

    assert_match "Caching dependency records for test", shell_output("#{bin}/licensed cache")
  end
end
