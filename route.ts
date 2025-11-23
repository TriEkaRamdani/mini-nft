import { ThirdwebSDK } from "thirdweb";
import { NextResponse } from "next/server";

export async function POST(req: Request) {
  const { fid } = await req.json();

  const sdk = new ThirdwebSDK("base", {
    secretKey: process.env.THIRDWEB_SECRET_KEY!,
  });

  const contract = await sdk.getContract(process.env.NFT_CONTRACT!);

  const tx = await contract.erc721.mint({
    name: `Profile NFT #${fid}`,
    image: `${process.env.NEXT_PUBLIC_BASE_URL}/api/preview?fid=${fid}`,
  });

  return NextResponse.json({
    status: "ok",
    tx: tx.receipt.transactionHash,
  });
}
