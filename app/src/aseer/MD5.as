package aseer
{
    import flash.utils.ByteArray;

    /**
     * 标准 MD5 实现，用于米米号口令的本地摘要（与官方网页登录表单保持一致）。
     */
    public class MD5
    {
        private static const SHIFTS:Array = [7,12,17,22,7,12,17,22,7,12,17,22,7,12,17,22,5,9,14,20,5,9,14,20,5,9,14,20,5,9,14,20,4,11,16,23,4,11,16,23,4,11,16,23,4,11,16,23,6,10,15,21,6,10,15,21,6,10,15,21,6,10,15,21];
        private static const TABLE:Array = [3614090360,3905402710,606105819,3250441966,4118548399,1200080426,2821735955,4249261313,1770035416,2336552879,4294925233,2304563134,1804603682,4254626195,2792965006,1236535329,4129170786,3225465664,643717713,3921069994,3593408605,38016083,3634488961,3889429448,568446438,3275163606,4107603335,1163531501,2850285829,4243563512,1735328473,2368359562,4294588738,2272392833,1839030562,4259657740,2763975236,1272893353,4139469664,3200236656,681279174,3936430074,3572445317,76029189,3654602809,3873151461,530742520,3299628645,4096336452,1126891415,2878612391,4237533241,1700485571,2399980690,4293915773,2240044497,1873313359,4264355552,2734768916,1309151649,4149444226,3174756917,718787259,3951481745];

        public static function hash(value:String):String
        {
            var bytes:ByteArray = new ByteArray();
            bytes.writeUTFBytes(value);
            return digest(bytes);
        }

        private static function digest(input:ByteArray):String
        {
            var a:uint = 1732584193;
            var b:uint = 0xEFCDAB89;
            var c:uint = 0x98BADCFE;
            var d:uint = 0x10325476;
            var data:ByteArray = new ByteArray();
            data.endian = "littleEndian";
            input.position = 0;
            data.writeBytes(input);
            var bitLength:uint = input.length * 8;
            data.position = data.length;
            data.writeByte(128);
            while (data.length % 64 != 56)
            {
                data.writeByte(0);
            }
            data.writeUnsignedInt(bitLength);
            data.writeUnsignedInt(input.length >>> 29);
            data.position = 0;

            while (data.bytesAvailable >= 64)
            {
                var m:Array = [];
                for (var i:int = 0; i < 16; i++)
                {
                    m[i] = data.readUnsignedInt();
                }
                var aa:uint = a;
                var bb:uint = b;
                var cc:uint = c;
                var dd:uint = d;
                var j:int;
                var f:uint;
                var g:int;
                for (j = 0; j < 64; j++)
                {
                    if (j < 16)
                    {
                        f = (bb & cc) | (~bb & dd);
                        g = j;
                    }
                    else if (j < 32)
                    {
                        f = (dd & bb) | (~dd & cc);
                        g = (5 * j + 1) % 16;
                    }
                    else if (j < 48)
                    {
                        f = bb ^ cc ^ dd;
                        g = (3 * j + 5) % 16;
                    }
                    else
                    {
                        f = cc ^ (bb | ~dd);
                        g = (7 * j) % 16;
                    }
                    f = uint(f + aa + uint(TABLE[j]) + uint(m[g]));
                    aa = dd;
                    dd = cc;
                    cc = bb;
                    var shift:int = int(SHIFTS[j]);
                    bb = uint(bb + ((f << shift) | (f >>> (32 - shift))));
                }
                a = uint(a + aa);
                b = uint(b + bb);
                c = uint(c + cc);
                d = uint(d + dd);
            }

            var out:ByteArray = new ByteArray();
            out.endian = "littleEndian";
            out.writeUnsignedInt(a);
            out.writeUnsignedInt(b);
            out.writeUnsignedInt(c);
            out.writeUnsignedInt(d);
            out.position = 0;
            var hex:String = "";
            for (var k:int = 0; k < 16; k++)
            {
                var v:int = out.readUnsignedByte();
                hex += (v < 16 ? "0" : "") + v.toString(16);
            }
            return hex;
        }
    }
}
