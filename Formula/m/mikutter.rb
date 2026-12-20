class Mikutter < Formula
  desc "Extensible Twitter client"
  homepage "https://mikutter.hachune.net/"
  url "https://mikutter.hachune.net/bin/mikutter-5.1.2.tar.gz"
  sha256 "ac5d5cc386dd03d544d34a2fd2e5c73e38985eb2fcbe98e7137931de04bb6433"
  license "MIT"
  head "git://mikutter.hachune.net/mikutter.git", branch: "master"

  bottle do
    manifest_sha256 "9cc0eb7c0873e764d157a9de69f6f953346cbce2c001a772d5b7a6272d9bca09"
    sha256 cellar: :any,                 arm64_golden_gate: "6a499ea9a2fe473f16789cf449aa8de5368627e14df997e6a8675a542d1a57af"
    sha256 cellar: :any,                 arm64_tahoe:       "7490c04f633cb2be02befd113c2808f4157c64d8e4916d84c2c8db1f531a4c2e"
    sha256 cellar: :any,                 arm64_sequoia:     "6d80163010cc21ea16cac7c096b33a687c2616e6fbe6bba46b00aed1ff5b0819"
    sha256 cellar: :any,                 arm64_sonoma:      "06fc511c670b0568aee83aae0cf53fcb6be315352eaf2812a4583db75a99747b"
    sha256 cellar: :any,                 sonoma:            "64d58bcd68598dac0653ba362eb283ac2379cc07ccf4c460971788e679085ecc"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "5ff0a19b16293983110f8b9af06464a1aecf6322c185981a72a168e6184cd5fa"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "4bdc4b967cf1ae1fc24f59b9407a11b36b1cc9c53768015fad2f6625c4a686ed"
  end

  depends_on "at-spi2-core"
  depends_on "cairo"
  depends_on "fontconfig"
  depends_on "freetype"
  depends_on "gdk-pixbuf"
  depends_on "glib"
  depends_on "gobject-introspection"
  depends_on "gtk+3"
  depends_on "harfbuzz"
  depends_on "pango"
  depends_on "ruby"

  uses_from_macos "libffi"
  uses_from_macos "libxml2" # for nokogiri
  uses_from_macos "libxslt" # for nokogiri

  on_macos do
    depends_on "gettext"
    depends_on "terminal-notifier"
  end

  on_linux do
    depends_on "zlib-ng-compat"
  end

  # `gtk3` 4.2.1 from upstream fails to build against current glib releases.
  # Keep the ruby-gnome stack in sync.

  resource "addressable" do
    url "https://rubygems.org/downloads/addressable-2.9.2.gem"
    sha256 "9117c7e7d6ee07230e75ce41fb9401ae55354dc654fcd0e862ba41d539e9a610"
  end

  resource "atk" do
    url "https://rubygems.org/downloads/atk-4.3.6.gem"
    sha256 "b0ca3352c70ba17ec7a99a3a11454c5261bd5b24e7a3e9711d86f6dd32aa74fa"
  end

  resource "cairo" do
    url "https://rubygems.org/downloads/cairo-1.18.5.gem"
    sha256 "e57356141c91748061b10260e185735bd6e2288ab81ab300a6de3adfa270a623"
  end

  resource "cairo-gobject" do
    url "https://rubygems.org/downloads/cairo-gobject-4.3.6.gem"
    sha256 "66e8b6ed3f78d8c7bb389b08a6b68e756ac95df02ed2433cc94ac03101a4abc3"
  end

  resource "delayer" do
    url "https://rubygems.org/downloads/delayer-1.2.1.gem"
    sha256 "393c5e2e199391640814ba57da84f6e849e3f9bb250e0ce571d1f16eacf1b591"
  end

  resource "delayer-deferred" do
    url "https://rubygems.org/downloads/delayer-deferred-2.2.0.gem"
    sha256 "5b0b6df6cf646347105252fd189d3cb5e77d8e56c4a9d7f0654a6b6687564d44"
  end

  resource "diva" do
    url "https://rubygems.org/downloads/diva-2.0.1.gem"
    sha256 "bf70f14e092ba9d05ef5a46c6b359b43310c0478cb371a68a3543ca7ae8953d8"
  end

  resource "fiddle" do
    url "https://rubygems.org/downloads/fiddle-1.1.9.gem"
    sha256 "1caf25cf1d98005b30de44dc6a5f9db7b3bc599e880a30596b9ecdc1376904e2"
  end

  resource "forwardable" do
    url "https://rubygems.org/downloads/forwardable-1.4.0.gem"
    sha256 "f1cd40cc9812937980e1c76f1aa053660990a7c9b6a98fc37d945468afcce838"
  end

  resource "gdk3" do
    url "https://rubygems.org/downloads/gdk3-4.3.6.gem"
    sha256 "8567ed324de1226fa7cfb5ee2e51e70adc589822c0e277f40276b6d9abc48e8b"
  end

  resource "gdk_pixbuf2" do
    url "https://rubygems.org/downloads/gdk_pixbuf2-4.3.6.gem"
    sha256 "c2565b92f1ea79063625dc3c36e17cfe7d9d536751d4ab79cffde05d2c221bc6"
  end

  resource "gettext" do
    url "https://rubygems.org/downloads/gettext-3.4.1.gem"
    sha256 "de618ae3dae3580092fbbe71d7b8b6aee4e417be9198ef1dce513dff4cc277a0"
  end

  resource "gio2" do
    url "https://rubygems.org/downloads/gio2-4.3.6.gem"
    sha256 "51d37db1614124b4dc0f7fd967cf90a37afb36e12e61de532cd9c21492ded5a5"
  end

  resource "glib2" do
    url "https://rubygems.org/downloads/glib2-4.3.6.gem"
    sha256 "d21cec76d847363b4c1864aeb848133e705a0dbc35dbc4753016822dcf80e1cc"
  end

  resource "gobject-introspection" do
    url "https://rubygems.org/downloads/gobject-introspection-4.3.6.gem"
    sha256 "6f09f66555bec243e258238be76b5d530604e88c1ba069d76a1b6613bc75876b"
  end

  resource "gtk3" do
    url "https://rubygems.org/downloads/gtk3-4.3.6.gem"
    sha256 "aded2114051b3290ebbe9170287de6dfcc06ddc5127d56543ebedd2e80a69c99"
  end

  resource "httpclient" do
    url "https://rubygems.org/downloads/httpclient-2.11.0.gem"
    sha256 "9ebadb93fa2815f1916932546db49dc03e85902af04deb2c4a6ddf7bbd54ea89"
  end

  resource "instance_storage" do
    url "https://rubygems.org/downloads/instance_storage-1.0.0.gem"
    sha256 "f41e64da2fe4f5f7d6c8cf9809ef898e660870f39d4e5569c293b584a12bce22"
  end

  resource "json" do
    url "https://rubygems.org/gems/json-3.3.2.gem"
    sha256 "c0bb984ea82012f44b89384d10769b0898030c1068acc5f1cd1b4f2d7ff17759"
  end

  resource "locale" do
    url "https://rubygems.org/downloads/locale-2.1.5.gem"
    sha256 "1c6803e8aa6bdb2c29e91945d095050601bf6d58474993575adf6f3b89b32ef4"
  end

  resource "matrix" do
    url "https://rubygems.org/downloads/matrix-0.4.3.gem"
    sha256 "a0d5ab7ddcc1973ff690ab361b67f359acbb16958d1dc072b8b956a286564c5b"
  end

  resource "memoist" do
    url "https://rubygems.org/downloads/memoist-0.16.2.gem"
    sha256 "a52c53a3f25b5875151670b2f3fd44388633486dc0f09f9a7150ead1e3bf3c45"
  end

  resource "mini_portile2" do
    url "https://rubygems.org/downloads/mini_portile2-2.8.9.gem"
    sha256 "0cd7c7f824e010c072e33f68bc02d85a00aeb6fce05bb4819c03dfd3c140c289"
  end

  resource "moneta" do
    url "https://rubygems.org/downloads/moneta-1.6.0.gem"
    sha256 "73f4dfc690399b3e5093d36f3a07c2b2dc174e414fa8e14bd90ab82b2d9644c0"
  end

  resource "mutex_m" do
    url "https://rubygems.org/downloads/mutex_m-0.3.0.gem"
    sha256 "cfcb04ac16b69c4813777022fdceda24e9f798e48092a2b817eb4c0a782b0751"
  end

  resource "native-package-installer" do
    url "https://rubygems.org/downloads/native-package-installer-1.1.9.gem"
    sha256 "fbb41b6b22750791a4304f0a0aeea3dd837668892117f49c4caf2e8e0f4e792f"
  end

  resource "nokogiri" do
    url "https://rubygems.org/downloads/nokogiri-1.19.8.gem"
    sha256 "b0ad8493e2cadfa57aa0491661e163290e1620666d696b3ef046e1cf8e9c3f00"
  end

  resource "observer" do
    url "https://rubygems.org/downloads/observer-0.1.2.gem"
    sha256 "d8a3107131ba661138d748e7be3dbafc0d82e732fffba9fccb3d7829880950ac"
  end

  resource "pango" do
    url "https://rubygems.org/downloads/pango-4.3.6.gem"
    sha256 "04ebb355a78b20fac0153d320452b5e2d4c3624ed35ce54c526c90df767cbedc"
  end

  resource "pkg-config" do
    url "https://rubygems.org/downloads/pkg-config-1.6.8.gem"
    sha256 "7045fa6e185929fa7329f39c6fac934b0df70d643f3e0954c4a2e592355ea2e8"
  end

  resource "pluggaloid" do
    url "https://rubygems.org/downloads/pluggaloid-1.7.0.gem"
    sha256 "81ab86af2a09f5cfaa5a0c1e8ae8c77242726901a16dbfadb1d9509ad6787eeb"
  end

  resource "prime" do
    url "https://rubygems.org/downloads/prime-0.1.4.gem"
    sha256 "4d755ebf7c2994a6f3a3fee0d072063be3fff2d4042ebff6cd5eebd4747a225e"
  end

  resource "public_suffix" do
    url "https://rubygems.org/downloads/public_suffix-7.1.0.gem"
    sha256 "065ce917c650e71ed3b79f29f950cc64bcec8bf360baf664e0d850a8f3d79db9"
  end

  resource "racc" do
    url "https://rubygems.org/downloads/racc-1.8.1.gem"
    sha256 "4a7f6929691dbec8b5209a0b373bc2614882b55fc5d2e447a21aaa691303d62f"
  end

  resource "rake" do
    url "https://rubygems.org/downloads/rake-13.4.2.gem"
    sha256 "cb825b2bd5f1f8e91ca37bddb4b9aaf345551b4731da62949be002fa89283701"
  end

  resource "red-colors" do
    url "https://rubygems.org/downloads/red-colors-0.5.0.gem"
    sha256 "0a33f603d1843035fe467485ba4461022e3b5a2de9a0f0371e7cc0939b99ad19"
  end

  resource "singleton" do
    url "https://rubygems.org/downloads/singleton-0.3.0.gem"
    sha256 "83ea1bca5f4aa34d00305ab842a7862ea5a8a11c73d362cb52379d94e9615778"
  end

  resource "text" do
    url "https://rubygems.org/downloads/text-1.3.1.gem"
    sha256 "2fbbbc82c1ce79c4195b13018a87cbb00d762bda39241bb3cdc32792759dd3f4"
  end

  resource "typed-array" do
    url "https://rubygems.org/downloads/typed-array-0.1.2.gem"
    sha256 "891fa1de2cdccad5f9e03936569c3c15d413d8c6658e2edfe439d9386d169b62"
  end

  deny_network_access!

  def install
    (lib/"mikutter/vendor").mkpath
    (buildpath/"vendor/cache").mkpath
    resources.each do |r|
      r.unpack buildpath/"vendor/cache"
    end

    # This is annoying - if the gemfile lists test group gems at all,
    # even if we've explicitly requested to install without them,
    # bundle install --cache will fail because it can't find those gems.
    # Handle this by modifying the gemfile to remove these gems.
    gemfile_lines = []
    test_group = false
    File.read("Gemfile").each_line do |line|
      line.chomp!

      # If this is the closing part of the test group,
      # swallow this line and then allow writing the test of the file.
      if test_group && line == "end"
        test_group = false
        next
      # If we're still inside the test group, skip writing.
      elsif test_group
        next
      end

      # If this is the start of the test group, skip writing it and mark
      # this as part of the group.
      if line.include?("group :test")
        test_group = true
      else
        gemfile_lines << line
      end
    end

    (buildpath/"Gemfile").atomic_write "#{gemfile_lines.join("\n")}\n"
    # mikutter's plugin Gemfile hard-pins gtk3 4.2.1, so Bundler will ignore
    # the updated vendored ruby-gnome resources unless we rewrite that pin.
    inreplace "plugin/gtk3/Gemfile", "'4.2.1'", "'4.3.6'"
    system "bundle", "config", "build.nokogiri", "--use-system-libraries"
    system "bundle", "config", "set", "--local", "path", "#{lib}/mikutter/vendor"
    system "bundle", "install", "--local"

    rm_r("vendor")
    (lib/"mikutter").install "plugin"
    libexec.install Dir["*"]

    ruby_series = Formula["ruby"].any_installed_version.major_minor.to_s
    env = {
      DISABLE_BUNDLER_SETUP: "1",
      GEM_HOME:              HOMEBREW_PREFIX/"lib/mikutter/vendor/ruby/#{ruby_series}.0",
      GTK_PATH:              HOMEBREW_PREFIX/"lib/gtk-2.0",
    }

    (bin/"mikutter").write_env_script formula_opt_bin("ruby")/"ruby", "#{libexec}/mikutter.rb", env
    pkgshare.install_symlink libexec/"core/skin"

    # enable other formulae to install plugins
    libexec.install_symlink HOMEBREW_PREFIX/"lib/mikutter/plugin"
  end

  test do
    (testpath/".mikutter/plugin/test_plugin/test_plugin.rb").write <<~RUBY
      # -*- coding: utf-8 -*-
      Plugin.create(:test_plugin) do
        require 'logger'

        Delayer.new do
          log = Logger.new(STDOUT)
          log.info("loaded test_plugin")
          exit
        end
      end

      # this is needed in order to boot mikutter >= 3.6.0
      class Post
        def self.primary_service
          nil
        end
      end
    RUBY
    system bin/"mikutter", "plugin_depends",
           testpath/".mikutter/plugin/test_plugin/test_plugin.rb"
    system bin/"mikutter", "--plugin=test_plugin", "--debug"
  end
end
