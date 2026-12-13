class Uffizzi < Formula
  desc "Self-serve developer platforms in minutes, not months with k8s virtual clusters"
  homepage "https://uffizzi.com"
  url "https://github.com/UffizziCloud/uffizzi_cli/archive/refs/tags/v2.4.21.tar.gz"
  sha256 "3f64e26f177fbf26840f0a3a044e26b1744eb139320cd94bc2a2e4e8111d0450"
  license "Apache-2.0"

  bottle do
    rebuild 1
    manifest_sha256 "349bc96596a617b5fd1df19b5442456d477369b58da77db86413a72d3a311ee7"
    sha256 cellar: :any, arm64_golden_gate: "8faf659b5a369d325d68b4e90e392a392b69b2855aa05a2e9dd8dcb776584f70"
    sha256 cellar: :any, arm64_tahoe:       "fb5fe8dce860eaf4a0280b3113df303e1a74ca051cab6f5a913305dbcff84fe4"
    sha256 cellar: :any, arm64_sequoia:     "42bf69c806126017b26dbdcef95d1a2381d1c07e4630d40c63d6bafd3175bb5f"
    sha256 cellar: :any, arm64_linux:       "a6bdbed756c584fc9ee7c8cb568aedd91c1fc18709eb2a1b65a017aa7fd2f27f"
    sha256 cellar: :any, x86_64_linux:      "750d270b269587ff13952c70df5e4a37d6b2b0fc373273133c5adcd1e27288c8"
  end

  # Gemfile pulls in incompatible versions of some dependencies. Upstream seems inactive.
  deprecate! date: "2025-12-26", because: :does_not_build
  disable! date: "2026-12-26", because: :does_not_build

  depends_on "ruby"
  depends_on "skaffold"

  conflicts_with "conserver", because: "both install `console` binaries"

  deny_network_access!

  def fetch
    ENV["BUNDLE_PATH"] = ".bundle"
    ENV.delete "BUNDLE_VERSION" # Gemfile.lock is incompatible with newer Bundler

    system "bundle", "cache", "--no-install"
  end

  def install
    ENV["GEM_HOME"] = libexec

    system "bundle", "install", "--local"
    system "gem", "build", "#{name}.gemspec"
    system "gem", "install", "--ignore-dependencies", "#{name}-cli-#{version}.gem"

    bin.install libexec/"bin/#{name}"
    bin.env_script_all_files(libexec/"bin", GEM_HOME: ENV["GEM_HOME"])
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/uffizzi version")
    server_url = "https://example.com"
    system bin/"uffizzi config set server #{server_url}"
    assert_match server_url, shell_output("#{bin}/uffizzi config get-value server")
  end
end
