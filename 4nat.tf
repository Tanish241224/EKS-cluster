resource "aws_eip" "nateip"{
    domain = "vpc"
    tags = {
        Name = "${local.env}-nat-eip"
    }
}

resource "aws_nat_gateway" "nat"{
   # vpc_id = aws_vpc.main.id
    allocation_id = aws_eip.nateip.id
    subnet_id = aws_subnet.public_zone1.id
    tags ={
        Name =  "${local.env}-nat-gateway"
    }

depends_on = [aws_internet_gateway.igw1]
}