class Fastlane < Formula
  desc "Easiest way to build and release mobile apps"
  homepage "https://fastlane.tools"
  url "https://github.com/fastlane/fastlane/archive/refs/tags/2.243.0.tar.gz"
  sha256 "77e1b10dd94e3aa1e6ab4bf8cf0774a541b98c63eb9c7ff4493835fd665926b9"
  license "MIT"
  head "https://github.com/fastlane/fastlane.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "f8b350977a1f25e7ead89085a0dc9a3534f5d7ea0696b70d133abdbdc9b3c20a"
    sha256 cellar: :any, arm64_golden_gate: "b1f163a8d36d0706cc8eab905287638e6c84577b2ad8244c1bb7de5609aa8977"
    sha256 cellar: :any, arm64_tahoe:       "63e86887b0a006d69d808903c12ac891e7b0587fafc167a27fab48e1f7be95a0"
    sha256 cellar: :any, arm64_sequoia:     "500bcfac05cb647e2dea1855b71aa58b02be4c26c30035189c04a888c0d0dc3a"
    sha256 cellar: :any, arm64_linux:       "6569890a8fb14d6e60cf1ee662fa0b4a12182ac4e9f5757eb2c741267f0ad8ce"
    sha256 cellar: :any, x86_64_linux:      "ed38de180ab0a38bc37e06932b686f4be019537975817342411248aebdd96de1"
  end

  depends_on "ruby"

  on_macos do
    depends_on "terminal-notifier"
  end

  def fastlane_gem_home
    ruby_version = Formula["ruby"].version.major_minor
    "${HOME}/.local/share/fastlane/#{ruby_version}.0"
  end

  def install
    ENV["GEM_HOME"] = libexec
    ENV["GEM_PATH"] = libexec
    ENV["LANG"] = "en_US.UTF-8"
    ENV["LC_ALL"] = "en_US.UTF-8"

    system "gem", "build", "fastlane.gemspec"
    system "gem", "install", "fastlane-#{version}.gem", "--no-document"

    (bin/"fastlane").write_env_script libexec/"bin/fastlane",
      PATH:                            "#{formula_opt_bin("ruby")}:#{libexec}/bin:#{fastlane_gem_home}/bin:$PATH",
      FASTLANE_INSTALLED_VIA_HOMEBREW: "true",
      GEM_HOME:                        "${FASTLANE_GEM_HOME:-#{fastlane_gem_home}}",
      GEM_PATH:                        "${FASTLANE_GEM_HOME:-#{fastlane_gem_home}}:#{libexec}"

    # Remove vendored pre-built binary
    terminal_notifier_dir = libexec.glob("gems/terminal-notifier-*/vendor/terminal-notifier").first
    rm_r(terminal_notifier_dir/"terminal-notifier.app")

    if OS.mac?
      ln_sf(
        (formula_opt_prefix("terminal-notifier")/"terminal-notifier.app").relative_path_from(terminal_notifier_dir),
        terminal_notifier_dir,
      )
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
