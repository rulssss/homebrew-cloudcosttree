class Cloudcosttree < Formula
  desc "Estimate AWS infrastructure costs in a hierarchical tree before you apply"
  homepage "https://cloudcosttree.com"
  # version is inferred from the release URL below (redundant to also set it
  # explicitly, per `brew audit`). :cannot_represent is Homebrew's own
  # documented way to mark a license no single SPDX id describes: the
  # official binary is the Apache-2.0 open-source core plus proprietary
  # CloudCostTree Roots features; see
  # https://github.com/rulssss/cloudcosttree/blob/main/LICENSE
  license :cannot_represent

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.52/cloudcosttree-darwin-arm64"
      sha256 "2b1c520bab17a042838c8e3785b0c4cd90064fc91b1250ec54be848de2d31f3a"
    else
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.52/cloudcosttree-darwin-amd64"
      sha256 "72977f791e6463e1f78735045897d5ce5e5ecd8d0057f2816de0cfcf6f99cc5c"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.52/cloudcosttree-linux-arm64"
      sha256 "09f9718b631ec0592cfa94e0df17d5182e0d67ea68a6fe4e85693f3d5d40e774"
    else
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.52/cloudcosttree-linux-amd64"
      sha256 "abc8be97e1ac25db8a75e2a9ee7a55356d0cd2312f56dc1091f9bd3e4cd4d8fe"
    end
  end

  # The bundled price catalog (see the main repo's README: "data/prices.json
  # travels with it, so a plain analyze/tree/diff run needs no AWS account").
  # Installed at bin/data/prices.json, alongside the binary -- DefaultPricesPath
  # (pkg/cost/catalog.go) checks <dir of the running executable>/data/prices.json
  # as its second-priority lookup, and Go's os.Executable() resolves through
  # Homebrew's opt/bin symlink to the real Cellar path, confirmed by testing
  # this exact layout locally before publishing. `brew audit` flags this as
  # "non-executable file in bin" -- a deliberate exception, not an oversight:
  # moving prices.json to the "correct" pkgshare location would mean the
  # binary can't find it without a wrapper script or an explicit --prices
  # flag on every invocation, defeating the whole "just works out of the
  # box" point of bundling it. This is a personal tap, not a homebrew-core
  # submission, so this style warning doesn't block anything.
  resource "prices" do
    url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.52/prices.json"
    sha256 "11a5b8fcb2986ea564ff05b339e37272c25eef8530a9d8009db1e8fbcbebcbc9"
  end

  def install
    bin.install Dir["cloudcosttree-*"].first => "cloudcosttree"
    resource("prices").stage do
      (bin/"data").install "prices.json"
    end
  end

  test do
    system "#{bin}/cloudcosttree", "--help"
  end
end
