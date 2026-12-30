class Fastlane < Formula
  desc "Easiest way to build and release mobile apps"
  homepage "https://fastlane.tools"
  url "https://github.com/fastlane/fastlane/archive/refs/tags/2.243.1.tar.gz"
  sha256 "5599239ac649ab51cd7d07f5944be204f26f3041ffa9208303721266385d1ae2"
  license "MIT"
  head "https://github.com/fastlane/fastlane.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "40845e262e832710c37f4361abb6048778725853d1d435e26ff39bb5a6613d45"
    sha256 cellar: :any, arm64_golden_gate: "b508b271107396f4fda5695a7c6fdd314df30fba3b40ed68013b67f7b7916ee9"
    sha256 cellar: :any, arm64_tahoe:       "50d19cf3ba8dfc6d3583041d18416d55ac03f078c9319baaa0b66f4cd035be74"
    sha256 cellar: :any, arm64_sequoia:     "aea53de8fc1d8038d4e509bd064f7599346a3620b91a86d9f8301809cb65a091"
    sha256 cellar: :any, arm64_linux:       "7d4e0de2388d66a7d05b78500c4875930c83cee38edda41037f3cb14fb221f06"
    sha256 cellar: :any, x86_64_linux:      "e53ff6f94ad37121de954eec686403fdfa16c302ae52cd506134a53cc2cadf08"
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
