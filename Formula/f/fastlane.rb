class Fastlane < Formula
  desc "Easiest way to build and release mobile apps"
  homepage "https://fastlane.tools"
  url "https://github.com/fastlane/fastlane/archive/refs/tags/2.243.0.tar.gz"
  sha256 "77e1b10dd94e3aa1e6ab4bf8cf0774a541b98c63eb9c7ff4493835fd665926b9"
  license "MIT"
  revision 1
  head "https://github.com/fastlane/fastlane.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    rebuild 1
    manifest_sha256 "5a54ffb1242b9bdbc5713a0d06cd2e6ac45664718ff1ce999f22699860cc2262"
    sha256 cellar: :any, arm64_golden_gate: "fe1a212353ec74ae9a24caa9cf793414a1f3b2a161311146a4631db3f09892cf"
    sha256 cellar: :any, arm64_tahoe:       "42ff0e1364ce3d9cb17460dff9dff20164cc33540438cf521739bf2d1bde587a"
    sha256 cellar: :any, arm64_sequoia:     "a1dc0541d85caa3a3c25169617eeb9b68dda7ebb1bb92b84ca1ab2fd4b1177b7"
    sha256 cellar: :any, arm64_linux:       "c75c23fa2e28ea0d2d5f0ec6385f37b8bb91f7c1529d5d40dd06042696b55b7d"
    sha256 cellar: :any, x86_64_linux:      "e1b25aee7acd910a641bd131ca834101f1a4d4fe3cda00cab0a0e364df116d17"
  end

  depends_on "openssl@4"
  depends_on "ruby"

  on_macos do
    depends_on xcode: :build # for xcodebuild
    depends_on "terminal-notifier"
  end

  # TODO: Add `on_macos` when autobump correctly is able to handle these
  resource "xcov-core" do
    url "https://github.com/fastlane-community/xcov-core/archive/refs/tags/1.0.tar.gz"
    sha256 "6d762db62759752f2dc49beabef10f569a3aa349b412b792fcceac9c76c5a236"

    livecheck do
      url :url
    end
  end

  deny_network_access!

  def fastlane_gem_home
    ruby_version = Formula["ruby"].version.major_minor
    "${HOME}/.local/share/fastlane/#{ruby_version}.0"
  end

  def fetch
    system "bundle", "cache", "--no-install"
  end

  def install
    ENV["GEM_HOME"] = libexec
    ENV["GEM_PATH"] = libexec
    ENV["LANG"] = "en_US.UTF-8"
    ENV["LC_ALL"] = "en_US.UTF-8"

    system "bundle", "config", "unset", "path"
    system "bundle", "install", "--local"
    system "gem", "build", "fastlane.gemspec"
    system "gem", "install", "--ignore-dependencies", "--no-document", "fastlane-#{version}.gem"

    (bin/"fastlane").write_env_script libexec/"bin/fastlane",
      PATH:                            "#{formula_opt_bin("ruby")}:#{libexec}/bin:#{fastlane_gem_home}/bin:$PATH",
      FASTLANE_INSTALLED_VIA_HOMEBREW: "true",
      GEM_HOME:                        "${FASTLANE_GEM_HOME:-#{fastlane_gem_home}}",
      GEM_PATH:                        "${FASTLANE_GEM_HOME:-#{fastlane_gem_home}}:#{libexec}"

    # Remove vendored pre-built binary
    terminal_notifier_dir = libexec.glob("gems/terminal-notifier-*/vendor/terminal-notifier").first
    rm_r(terminal_notifier_dir/"terminal-notifier.app")

    return unless OS.mac?

    app = formula_opt_prefix("terminal-notifier")/"terminal-notifier.app"
    ln_s app.relative_path_from(terminal_notifier_dir), terminal_notifier_dir

    # Replace pre-built xcov-core binary. Remove pre-built xcov-core-legacy binary.
    xcov_core_bindir = libexec.glob("gems/xcov-*/lib/xcov-core/bin").first
    rm_r([xcov_core_bindir/"xcov-core", xcov_core_bindir/"xcov-core-legacy"])
    resource("xcov-core").stage do
      # https://github.com/fastlane-community/xcov-core/blob/1.0/.github/workflows/ci.yml#L31-L40
      xcodebuild "-project", "src/xcov-core.xcodeproj",
                 "-target", "xcov-core",
                 "-arch", Hardware::CPU.arch,
                 "-configuration", "Release",
                 "CODE_SIGNING_ALLOWED=NO",
                 "CONFIGURATION_BUILD_DIR=build/Release",
                 "MACOSX_DEPLOYMENT_TARGET=#{MacOS.version}"
      xcov_core_bindir.install "src/build/Release/xcov-core"
    end
  end

  def caveats
    <<~EOS
      Fastlane will install additional gems to FASTLANE_GEM_HOME, which defaults to
        #{fastlane_gem_home}
    EOS
  end

  test do
    ENV["LANG"] = "en_US.UTF-8"
    ENV["LC_ALL"] = "en_US.UTF-8"

    assert_match "fastlane #{version}", shell_output("#{bin}/fastlane --version")

    actions_output = shell_output("#{bin}/fastlane actions")
    assert_match "gym", actions_output
    assert_match "pilot", actions_output
    assert_match "screengrab", actions_output
    assert_match "supply", actions_output
  end
end
