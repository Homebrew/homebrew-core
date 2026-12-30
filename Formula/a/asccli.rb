class Asccli < Formula
  desc "App Store Connect CLI to manage apps, versions, and screenshots"
  homepage "https://github.com/tddworks/asc-cli"
  url "https://github.com/tddworks/asc-cli/archive/refs/tags/v0.19.4.tar.gz"
  sha256 "ad01186a47ace7577da7c6e8c2dd4b2ae4976677c23a5755d5504c2ef29b5f1b"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "e77af3a5fa2fa28e44a5a6e7f952585365aa6e5236d2f9f22b0c6cadf5c2d4a9"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7879b79a012e185571cea2a6476c3d0edbeaf3ab6756171537901c9a916fbbf1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a5ff605e0f464a3b277a5164dcd8236d8ee6ac3f43b6b23ac7305c02e5847e53"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8a5cfa44908a87919b921b41f1f3d74a92bb5f40a00315f736467e116f03fdf2"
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
