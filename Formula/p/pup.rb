class Pup < Formula
  desc "CLI companion with 200+ commands across 33+ Datadog products"
  homepage "https://www.datadoghq.com"
  url "https://github.com/DataDog/pup/releases/download/v3.2.1/pup_3.2.1_source.tar.gz"
  sha256 "cf6a8428047fe39df8e73d642cf24ff04fc744a3bcee0ff2890f14313a19142c"
  license "Apache-2.0"
  head "https://github.com/DataDog/pup.git", branch: "main"

  bottle do
    manifest_sha256 "da1f9ed4fc830ff9922cc595169827245c29fb47592339353e4991916918a38c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b1eab41d58c856e894754e8b958a2431aa92b10b636b8c50dd79be76a7f469ee"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "69528acc91e4ef8b7638a4cdb1bbe849d18b2305ef117bbfc1de8d02a5354496"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7de5d1ea623efb15e72a3dbb660b1e75130db8fa037945d6a210ad126a043410"
    sha256 cellar: :any,                 arm64_linux:       "c3a215566dc8ef7fa4c7954883712754a016d3bb03d6ad177820eb5ffdcc9a35"
    sha256 cellar: :any,                 x86_64_linux:      "312b6b8bba260255c42aabfadcc8a6279ee24ce727db07e09129f7e43252ca19"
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
