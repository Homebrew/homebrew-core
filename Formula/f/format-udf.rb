class FormatUdf < Formula
  desc "Bash script to format a block device to UDF"
  homepage "https://github.com/JElchison/format-udf"
  url "https://github.com/JElchison/format-udf/archive/refs/tags/1.8.0.tar.gz"
  sha256 "52854097db9044d729fbd7cff012f4b554df01c15225ee17ec159c71da174c8d"
  license "GPL-2.0-or-later"

  bottle do
    rebuild 1
    manifest_sha256 "099a008c93363aede6fa4b9555be1b9812caab2c0558641af785e99f879c93cb"
    sha256 cellar: :any_skip_relocation, all: "ba8a2952eb6a60e6660c71d6054d6a0adc3d450d5532ef270f2849a0fd13849d"
  end

  deny_network_access!

  def install
    bin.install "format-udf.sh" => "format-udf"
  end

  test do
    system bin/"format-udf", "-h"
  end
end
