class Pup < Formula
  desc "CLI companion with 200+ commands across 33+ Datadog products"
  homepage "https://www.datadoghq.com"
  url "https://github.com/DataDog/pup/releases/download/v3.0.2/pup_3.0.2_source.tar.gz"
  sha256 "38ca8adb01081aecde6caf4411ff4dcdf5b06c021604edc228e353dfd0dc0c3c"
  license "Apache-2.0"
  head "https://github.com/DataDog/pup.git", branch: "main"

  bottle do
    manifest_sha256 "3d39c25f5ff0fb2e3acd6a6fcf651b914703570a100b3b943d496f4e80ac884b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f0bce470ab39aa9b3bcbef0dbd1fb6a8a7763f6e27bb34536ae87caf6a7c9b03"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7f75bacc6a2ab94eed28087e3c8dc888152b3ebf4b8cbe9c057e2e8c5a02c096"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4363e843ee2f9ed9bd85535862ae68d610b89301515e0ec8610bf7a61ca4fd2d"
    sha256 cellar: :any,                 arm64_linux:       "2bed03225316beed13a666bbc60292f05bfb937e27a974ac3769b6cc306abfbf"
    sha256 cellar: :any,                 x86_64_linux:      "3f9464c3465e67483bb36e4e70425477997e63f17cc2ada46bbeea6485117092"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "openssl@4"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args

    generate_completions_from_executable(bin/"pup", "completions")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/pup --version")
    assert_match "Use pup CLI or generate code", shell_output("#{bin}/pup skills list")
  end
end
