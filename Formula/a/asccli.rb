class Asccli < Formula
  desc "App Store Connect CLI to manage apps, versions, and screenshots"
  homepage "https://github.com/tddworks/asc-cli"
  url "https://github.com/tddworks/asc-cli/archive/refs/tags/v0.19.3.tar.gz"
  sha256 "d1e756fbbf012ef37de817effbb958f5e7f9d0c8e020aa0ccc057e939e1c8465"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "f480574497a932bfa04c42cf35f8fa06ee8753b19ddc00ea0d3d88af598f3c24"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b32b1a2926e88e12ac0469077a8d8f768fb604aed0f2ba033127a457379995d9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "971ea871526abc74716a743f3d5fabb57033716f9054c41f79c9377eb12b467b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8b42d4ebc56c531261d984f478e8ffd8dfae56080b52deb32f3356565d5ee219"
  end

  depends_on xcode: ["26.0", :build]
  depends_on macos: :sequoia

  uses_from_macos "swift" => :build

  conflicts_with "asc", because: "both install `asc` binaries"

  deny_network_access!

  def fetch
    # Fix Swift 6.4 runtime compatibility: https://github.com/apple/swift-collections/issues/733
    inreplace "Package.resolved", <<-OLD, <<-NEW
        "revision" : "a66de878e87ef5a3d5d390e0f6d9002aa5541a43",
        "version" : "1.7.0"
    OLD
        "revision" : "98ef3c98609a1e31b7e157b5b619579001a789d6",
        "version" : "1.7.1"
    NEW
    # SwiftPM tries to apply its own sandbox, which cannot nest inside the
    # build sandbox; Homebrew's sandbox still confines the whole process.
    system "swift", "package", "resolve", "--disable-sandbox"
  end

  def install
    inreplace "Sources/ASCCommand/Version.swift", 'let ascVersion = "0.1.3"', %Q(let ascVersion = "#{version}")
    system "swift", "build", *std_swift_args
    bin.install ".build/release/asc"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/asc --version")

    # `auth check` resolves credentials from the environment and prints the
    # account status as JSON, exercising real functionality with no network
    # access. Throwaway credentials keep the test self-contained.
    ENV["ASC_KEY_ID"] = "TESTKEYID"
    ENV["ASC_ISSUER_ID"] = "00000000-0000-0000-0000-000000000000"
    ENV["ASC_PRIVATE_KEY"] = "-----BEGIN PRIVATE KEY-----\nTEST\n-----END PRIVATE KEY-----"
    status = shell_output("#{bin}/asc auth check")
    assert_match "keyID", status
    assert_match "issuerID", status
  end
end
