class Skip < Formula
  desc "Tool for building Swift apps for Android"
  homepage "https://skip.dev"
  url "https://github.com/skiptools/skip/archive/refs/tags/1.9.24.tar.gz"
  sha256 "39f014a6e70a198f1a664e029bf09264757fa8dafdd321f182b52f7f3b8cf612"
  license "Apache-2.0" => { with: "Swift-exception" }
  head "https://github.com/skiptools/skip.git", branch: "main"

  bottle do
    manifest_sha256 "8e193a0a69f8fb9e425c75120eaad784e89be0029e3557826022d731d2b9df2d"
    sha256 arm64_golden_gate: "400cbeca83f1e828a22e6051f65c429ab267e6910355179189ad8f5425c6a09a"
    sha256 arm64_tahoe:       "42055308c0b88bc1da46ebbc646ad118a2c2682e83e44ff6fe064ac6b10e1b02"
    sha256 arm64_sequoia:     "af17ebfb21fff42709820277b83b2c5fadb1e8aa2ad4dd64821caaacc874a172"
    sha256 arm64_linux:       "a1856919971aac2cf5312112ab56840ba6dece6bb923069792b7bb5b66b8e640"
    sha256 x86_64_linux:      "fd6214287e7ac26c870c630ff6d04ae467355822ce505f68a0cd3d38b78cb613"
  end

  depends_on "gradle"
  depends_on "openjdk"
  depends_on "swiftly"

  uses_from_macos "swift" => [:build, :test]
  uses_from_macos "curl"
  uses_from_macos "libxml2"

  on_macos do
    depends_on xcode: :build
  end

  on_linux do
    depends_on "libarchive"
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    # SwiftPM tries to apply its own sandbox, which cannot nest inside the
    # build sandbox; Homebrew's sandbox still confines the whole process.
    system "swift", "package", "--package-path", "skipstone", "resolve", "--disable-sandbox"
  end

  def install
    # FIXME: need to update brew as Swift 6.4.0+ doesn't use ld shim anymore
    if OS.linux?
      args = ENV["HOMEBREW_LIBRARY_PATHS"].to_s.split(":").flat_map { ["-Xlinker", "-L#{it}"] } +
             ENV["HOMEBREW_RPATH_PATHS"].to_s.split(":").flat_map { ["-Xlinker", "-rpath", "-Xlinker", it] }
    end

    system "swift", "build", "--package-path", "skipstone", "--product", "SkipRunner", *args, *std_swift_args
    bin.install "skipstone/.build/release/SkipRunner" => "skip"
    generate_completions_from_executable(bin/"skip", "--generate-completion-script")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/skip version")
    system bin/"skip", "welcome"
    system bin/"skip", "init", "--no-build", "--transpiled-app", "--appid", "some.app.id", "some-app", "SomeApp"
    assert_path_exists testpath/"some-app/Package.swift"
  end
end
