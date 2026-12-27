class Evernote2md < Formula
  desc "Convert Evernote .enex file to Markdown"
  homepage "https://github.com/wormi4ok/evernote2md"
  url "https://github.com/wormi4ok/evernote2md/archive/refs/tags/v0.23.2.tar.gz"
  sha256 "beb01b825880d24acc7726fb9d1ae1d6fd2a413b077cd83782572b02ae41b950"
  license "MIT"
  head "https://github.com/wormi4ok/evernote2md.git", branch: "master"

  bottle do
    manifest_sha256 "84c2d28eb3de9d0a77af24d1db62bdb7957c020ca4014b7be31fe1f33e30a15b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "75ead9d51e037a44a17707242f819fa1ec592712b949866b33d1fe06358fd1ee"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "75ead9d51e037a44a17707242f819fa1ec592712b949866b33d1fe06358fd1ee"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "75ead9d51e037a44a17707242f819fa1ec592712b949866b33d1fe06358fd1ee"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "089dca0985b5536ec66fdc47179c396101f9358a6f014bf33f7bfb25ebfe6a01"
    sha256 cellar: :any,                 x86_64_linux:      "d893e5340d9ce3411b5868e9c01f3ef8b05bee9ff0460dec7b5567bd256f53b5"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}")
  end

  test do
    (testpath/"export.enex").write <<~XML
      <?xml version="1.0" encoding="UTF-8"?>
      <!DOCTYPE en-export SYSTEM "http://xml.evernote.com/pub/evernote-export3.dtd">
      <en-export>
        <note>
          <title>Test</title>
          <content>
            <![CDATA[<?xml version="1.0" encoding="UTF-8" standalone="no"?>
      <!DOCTYPE en-note SYSTEM "http://xml.evernote.com/pub/enml2.dtd"><en-note><div><br /></div></en-note>]]>
          </content>
        </note>
      </en-export>
    XML
    system bin/"evernote2md", "export.enex"
    assert_path_exists testpath/"notes/Test.md"
  end
end
