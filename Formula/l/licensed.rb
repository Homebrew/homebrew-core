class Licensed < Formula
  desc "Cache and verify the licenses of dependencies"
  homepage "https://github.com/licensee/licensed"
  url "https://github.com/licensee/licensed.git",
      tag:      "v5.1.0",
      revision: "5cefad36349e5798ab0e4e33551907ff999ccbaa"
  license "MIT"
  revision 1

  bottle do
    rebuild 1
    manifest_sha256 "311cbc09f703daaec39c57060e90f01d2db0447c5c1c7dd52927db85fef1e25a"
    sha256 cellar: :any, arm64_golden_gate: "e2eeac5b7eb717261290df59dedaa37a3bb5c67153cac4c302426d070e356b1e"
    sha256 cellar: :any, arm64_tahoe:       "64c0cebfc6e18b08300eebb00595a68dee80e0b3d41dde4becea134692e31b9e"
    sha256 cellar: :any, arm64_sequoia:     "b4c436be7573d702f040a1c79c6793a4e9453f534d5430986650b4e5fb1275d1"
    sha256 cellar: :any, arm64_linux:       "92d8d409c4125ee462c6a647c25f09a9b3b03cb5f22c30bdf2fbff1d3264e041"
    sha256 cellar: :any, x86_64_linux:      "4fadf47fd07268288943edd83f306e18bb34ed1985f56f509ab721c1cc702ee2"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "libgit2@1.9" # TODO: migrate to `libgit2`, https://github.com/libgit2/rugged/issues/1019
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
