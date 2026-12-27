class Rhit < Formula
  desc "Nginx log explorer"
  homepage "https://dystroy.org/rhit/"
  url "https://github.com/Canop/rhit/archive/refs/tags/v2.1.0.tar.gz"
  sha256 "8142e59412b84459f578ea64f130fe4dfc9766a58efd5ce5b02189f3e77b98f1"
  license "MIT"
  head "https://github.com/Canop/rhit.git", branch: "main"

  bottle do
    manifest_sha256 "038dad0ec224d7d90841cb6355e3c6e0a4a888cb62409b397d2aa5574a3b53ce"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a6261d64820ad277dee129ef6418856b08454c58c2d36a36fc4bd7b2d5d44d93"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f1198fd40f23c20bda065c003038237ad14852afd928865128ad247adf1191d8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "11d26995cb518aecc49cf275603652ba8dd37301f13e76787db7dc8a955c0cae"
    sha256 cellar: :any,                 arm64_linux:       "e43359783859efe2def953996d2f3f2561cacfc97add2c39403a2f9ba511664d"
    sha256 cellar: :any,                 x86_64_linux:      "e8fa072cf7b5a5cb02a7648cf5557ade917a32c0f96f38dd489778de832fbd53"
  end

  depends_on "rust" => :build

  resource "homebrew-testdata", :test do
    url "https://raw.githubusercontent.com/Canop/rhit/c78d63b/test-data/access.log"
    sha256 "e9ec07d6c7267ec326aa3f28a02a8140215c2c769ac2fe51b6294152644165eb"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    require "pty"
    require "io/console"

    resource("homebrew-testdata").stage do
      output = ""
      PTY.spawn("#{bin}/rhit --silent-load --length 0 --color no access.log") do |r, _w, _pid|
        r.winsize = [80, 130]
        begin
          r.each_line { |line| output += line.gsub(/\r?\n/, "\n") }
        rescue Errno::EIO
          # GNU/Linux raises EIO when read is done on closed pty
        end
      end

      assert_match <<~EOS, output
        33,468 hits and 405M from 2021/01/22 to 2021/01/22
        ┌──────────┬──────┬─────┬────────────────────┐
        │   date   │ hits │bytes│0                33K│
        ├──────────┼──────┼─────┼────────────────────┤
        │2021/01/22│33,468│ 405M│████████████████████│
        └──────────┴──────┴─────┴────────────────────┘
      EOS
      assert_match <<~EOS, output
        HTTP status codes:
        ┌─────┬─────┬────┬────┐
        │ 2xx │ 3xx │4xx │5xx │
        ├─────┼─────┼────┼────┤
        │79.1%│14.9%│1.2%│4.8%│
        └─────┴─────┴────┴────┘
      EOS
    end
  end
end
