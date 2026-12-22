class Fvm < Formula
  desc "Manage Flutter SDK versions per project"
  homepage "https://fvm.app"
  url "https://github.com/leoafarias/fvm/archive/refs/tags/4.3.3.tar.gz"
  sha256 "1329a9920ed1fefebf36d5a3ff4d1de2ebf26b7021c6dec2ba455a8f7c55a57d"
  license "MIT"

  bottle do
    manifest_sha256 "03aca880813e6a90280048a3eab2ef3d17239338f3294c88b63b0ab124b1f270"
    sha256 cellar: :any,                 arm64_golden_gate: "a891ea105b35df051d91c6eb281fbe40dc113afb840cc5fde808f3a0771a2de5"
    sha256 cellar: :any,                 arm64_tahoe:       "5909469f06bc0d5d945f4153dd78246e50ec94a9308d298dc4363920034f2168"
    sha256 cellar: :any,                 arm64_sequoia:     "768f62f4793d5e3c43825aabed33a95a9240f4b9080a085b90b30145827a2a83"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "823e067e58d2c54636e78066a695ab70da597f39a9455e8201aeb2fa5013d293"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "6bb6087b544dd0d8346405b6d4e3477c73547a4f00924628ccc7c4a5a722bcd8"
  end

  depends_on "dart-sdk" => :build
  depends_on "dartaotruntime"

  deny_network_access!

  def fetch
    ENV["PUB_ENVIRONMENT"] = "homebrew:fvm"
    ENV["DART_SUPPRESS_ANALYTICS"] = "true"

    system "dart", "pub", "get"
  end

  def install
    ENV["DART_SUPPRESS_ANALYTICS"] = "true"

    system "dart", "compile", "aot-snapshot", "--output", "fvm.aot", "bin/main.dart"
    libexec.install "fvm.aot"

    (bin/"fvm").write <<~BASH
      #!/bin/bash
      exec "#{formula_opt_bin("dartaotruntime")}/dartaotruntime" "#{libexec}/fvm.aot" "$@"
    BASH
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/fvm --version")

    output = shell_output("#{bin}/fvm api context --compress")
    context = JSON.parse(output).fetch("context")
    assert_equal version.to_s, context.fetch("fvmVersion")
    assert_equal testpath.to_s, context.fetch("workingDirectory")

    assert_match "No SDKs have been installed yet.", shell_output("#{bin}/fvm list")
  end
end
