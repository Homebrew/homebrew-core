class AgePluginSe < Formula
  desc "Age plugin for Apple Secure Enclave"
  homepage "https://github.com/remko/age-plugin-se"
  url "https://github.com/remko/age-plugin-se/archive/refs/tags/v0.3.0.tar.gz"
  sha256 "41bc20cfd8017a16dffa9aa8c197b4aa332e8839ab989cdceb7e59c441b72738"
  license "MIT"
  head "https://github.com/remko/age-plugin-se.git", branch: "main"

  bottle do
    manifest_sha256 "c796b570c7270c180511ea5e57310853309128f7f3d5eb908042a23bd7bb602b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "98e824c524f8031275e683db5769f05c694e499b16d686867b9f41a46c08d042"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "527f6175e0924134004065b9028238b684ccbf23752e483170d0f5290e03c5e2"
    sha256 cellar: :any,                 arm64_linux:       "63f13144e3ccd59f6bbefaebaee62239ef27864edf12e8f964aac6ba559ab1b5"
    sha256 cellar: :any,                 x86_64_linux:      "6dc329a8135147c15ae098094e333b4eed46f867947213cbc75defc2e8123d6c"
  end

  depends_on "scdoc" => :build
  depends_on "age" => :test

  uses_from_macos "swift" => :build

  on_macos do
    depends_on macos: :tahoe # cannot build on Sequoia with Swift 6.2
  end

  deny_network_access!

  def fetch
    # SwiftPM tries to apply its own sandbox, which cannot nest inside the
    # build sandbox; Homebrew's sandbox still confines the whole process.
    system "swift", "package", "resolve", "--disable-sandbox"
  end

  def install
    args = ["PREFIX=#{prefix}", "RELEASE=1", "SWIFT_BUILD_FLAGS=#{std_swift_args.join(" ")}"]
    system "make", *args, "all"
    system "make", *args, "install"
  end

  test do
    (testpath/"secret.txt").write "My secret"
    system "age", "--encrypt",
           "-r", "age1se1qgg72x2qfk9wg3wh0qg9u0v7l5dkq4jx69fv80p6wdus3ftg6flwg5dz2dp",
           "-o", "secret.txt.age", "secret.txt"
    assert_path_exists testpath/"secret.txt.age"

    assert_match version.to_s, shell_output("#{bin}/age-plugin-se --version")
  end
end
