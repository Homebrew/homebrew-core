class Ascelerate < Formula
  desc "Command-line tool for the App Store Connect API"
  homepage "https://ascelerate.dev"
  url "https://github.com/keremerkan/ascelerate/archive/refs/tags/v0.38.0.tar.gz"
  sha256 "89ac8e661dbbeee61aec3a9d9c0ae972988bb630a5bdef9a0bd6dc19eadbf438"
  license "MIT"
  head "https://github.com/keremerkan/ascelerate.git", branch: "main"

  bottle do
    manifest_sha256 "b25d8d647e821e2ae17693c4582fd8ac47ae698fe4ee39219bba273bab90ac65"
    sha256 arm64_golden_gate: "2d39dd7978a7a5d22a37e1f5a3c8eda40f55ef1e0964de9dc84941e46f028150"
    sha256 arm64_tahoe:       "b8a781fe74c37c92e0ff11a8399ab9bbbe1d22f34bc4b9c4cca6320ed68a3038"
    sha256 arm64_sequoia:     "da83a86ecfb58cf663eadf2b3386f456feedf1e68dde279b9dcb6f0482c6000b"
  end

  depends_on xcode: ["26.0", :build]
  depends_on macos: :sequoia

  deny_network_access!

  def fetch
    # SwiftPM tries to apply its own sandbox, which cannot nest inside the
    # build sandbox; Homebrew's sandbox still confines the whole process.
    system "swift", "package", "resolve", "--disable-sandbox"
  end

  def install
    # The generated App Store Connect client is one large module: optimizing it takes about 17 GB
    # of compiler memory, without optimization about 9 GB. The commands spend their time on the
    # network, so the unoptimized build runs as fast.
    system "swift", "build", *std_swift_args, "--product", "ascelerate", "-Xswiftc", "-Onone"
    bin.install ".build/release/ascelerate"
    generate_completions_from_executable(bin/"ascelerate", "--generate-completion-script")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/ascelerate version")
    assert_match "No configuration found", shell_output("#{bin}/ascelerate apps list 2>&1", 1)

    system bin/"ascelerate", "screenshot", "create-helper", "-o", testpath/"ScreenshotHelper.swift", "-y"
    assert_match "ScreenshotHelperVersion", (testpath/"ScreenshotHelper.swift").read
  end
end
