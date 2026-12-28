class Marmite < Formula
  desc "Static Site Generator for Blogs using Markdown"
  homepage "https://rochacbruno.github.io/marmite/"
  url "https://github.com/rochacbruno/marmite/archive/refs/tags/0.4.3.tar.gz"
  sha256 "f40d46ac3cdaa1a563db5801bfc8f07ad987cb5a397084e4c43c881fcd409bd0"
  license "AGPL-3.0-or-later"
  head "https://github.com/rochacbruno/marmite.git", branch: "main"

  bottle do
    manifest_sha256 "0e6177270a06a512d3508e9b15ea7c81110954fb208a322aed000bfd0883f227"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2fbde9eeacd1274af7a06d34a5f7efdf64d222fc451640f036830166a38a2276"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ae174323a61beaaaa537fe0f388778e50a2df669712fc7a3411ec03a080ba964"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7bbf503cf34afdf2df594ffa2bd5e8e5976a04585436678ee9c8855bdb3ea566"
    sha256 cellar: :any,                 arm64_linux:       "3787986f41d17207e9312d5238c10d800202d8b4a240c80842daed0636a0bed5"
    sha256 cellar: :any,                 x86_64_linux:      "70314dbeaf623fa9e630bf6d9210c6b3cc10855c54a5af2b100900fda969963c"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/marmite --version")

    system bin/"marmite", testpath/"site", "--init-site"
    assert_path_exists testpath/"site"
  end
end
