class Ryl < Formula
  desc "Fast YAML linter and formatter written in Rust"
  homepage "https://ryl-docs.pages.dev"
  url "https://github.com/owenlamont/ryl/archive/refs/tags/v0.31.0.tar.gz"
  sha256 "8634083cf8f198c9e9cc1a7d46873823f190f4d3eb35037996c75624c4f5b15e"
  license "MIT"

  bottle do
    manifest_sha256 "aed0b89de43cbab1fb679398d6737685a895dc051e3489d6ce167fa4abfe8ea3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a57552cd1332f47ddc08449975aaf9864c66d26ef3053537f382fc872ab048b8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9ec077dc21252f468c446a0320f8b985d09b6ed442ab768c473e4c5671c7d5cf"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "452c8f36ab42c3be8761178d2eda3fbee40828468308364201692a5710e470a5"
    sha256 cellar: :any,                 arm64_linux:       "11ea215e4c562f93c793eaa3e006bd3c48571819c9cdac145ea04a0819cc030a"
    sha256 cellar: :any,                 x86_64_linux:      "1d6a5c374ea5ac751410dc242ab1d36a9beaeb696467bc4076fc173413338971"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
    generate_completions_from_executable(bin/"ryl", "--generate-completions")
  end

  test do
    (testpath/"valid.yaml").write <<~YAML
      %YAML 1.2
      ---
      ...
    YAML
    system bin/"ryl", "check", "--enable", "ALL", "valid.yaml"
  end
end
