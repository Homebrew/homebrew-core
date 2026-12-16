class Oranda < Formula
  desc "Generate beautiful landing pages for your developer tools"
  homepage "https://axodotdev.github.io/oranda/"
  url "https://github.com/axodotdev/oranda/archive/refs/tags/v0.6.5.tar.gz"
  sha256 "456baf2b8e36ad6492d5d7a6d2b47b48be87c957db9068500dfd82897462d5bd"
  license any_of: ["Apache-2.0", "MIT"]
  head "https://github.com/axodotdev/oranda.git", branch: "main"

  bottle do
    manifest_sha256 "9b35b01acb4d8a8a30030121c53dbbde04c1319bdb4c122ec18003f99317cf3e"
    sha256 cellar: :any,                 arm64_golden_gate: "e1836120f31633fee5238a6ad32eae93438765bf48f31c8b57825ac3a5f56139"
    sha256 cellar: :any,                 arm64_tahoe:       "e17f884c4cddb137cd57345777732a9e94a156c6273ac37ce16ad7a463d20901"
    sha256 cellar: :any,                 arm64_sequoia:     "6355b74d463dc310169e38b54bd9faa4a957426aefcbb4457310208c4db98c81"
    sha256 cellar: :any,                 arm64_sonoma:      "d62d7a6ea26f3d47824cf8925c0b1ffe790f7bb22c989f4e2bdefaed2a044ea6"
    sha256 cellar: :any,                 arm64_ventura:     "50de4218c89b00ec55016d6af55f0c1781888a7d516cf0b61d848f825a6651f8"
    sha256 cellar: :any,                 sonoma:            "c6add9bb2ff35ff1ea1b11fc3ab1b5a4bf9a0c8c0a143b034853ab6a84f3c884"
    sha256 cellar: :any,                 ventura:           "a061b0b2c9e3da6abddad58b5602d41c92170ade938567656692799448ea122e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "72c26c23c373e5c900190b32733c567a4a8b8e898c7e9f0e385c6112ecc0be56"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "38453321aae36b4c54631ebaa74ca576f791c4fd5e608bcb5e45088c96a3219c"
  end

  # Last release on 2024-08-08 and depends on unmaintained `oniguruma`
  # https://github.com/axodotdev/oranda/issues/721#issuecomment-3234127535
  deprecate! date: "2026-11-24", because: :unmaintained
  disable! date: "2027-11-24", because: :unmaintained

  depends_on "node" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "oniguruma"

  deny_network_access!

  def fetch
    cd "oranda-css" do
      system "npm", "ci", *std_npm_args(prefix: false)
    end
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["RUSTONIG_SYSTEM_LIBONIG"] = "1"

    # TODO: Switch back to `ENV["ORANDA_USE_TAILWIND_BINARY"] = "1"`
    # Issue ref: https://github.com/axodotdev/oranda/issues/719
    cd "oranda-css" do
      system "npm", "run", "build"
    end

    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match "oranda #{version}", shell_output("#{bin}/oranda --version")

    system bin/"oranda", "build"
    assert_path_exists testpath/"public/index.html"

    output_log = testpath/"output.log"
    with_test_process(bin/"oranda", "serve", [:out, :err] => output_log.to_s) do
      sleep 2
      assert_match "SUCCESS: Your project is available", output_log.read
    end
  end
end
