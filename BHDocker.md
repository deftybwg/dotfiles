## BloodHound with Docker
Rather than have to run neo4j and the bloodhound executable, you can spin up BloodHound quickly using docker. Once setup, you'll only need to run one line to start and stop BloodHound.

Setup:

Copy
#I'd recommend switching to root with the command:
sudo su
#If you don't want to, you'll just need to specify sudo before any double commands
#Make a directory in /opt called Bloodhound
cd /opt
mkdir Bloodhound
cd Bloodhound

#Make sure you're in the above Bloodhound folder in /opt for below steps
#Install Docker
sudo apt install docker.io && sudo apt install docker-compose

#Add your user to the docker group
sudo usermod -aG docker $USER
#OR don't bother with this usermod line if you're concerned about docker running
#as your main user

#Install Bloodhound
#Download the bloodhound docker compose file https://ghst.ly/get
#Option 1:
curl -L https://ghst.ly/getbhce > docker-compose.yml
#OR you may have to go with Option 2:
sudo curl -L https://ghst.ly/getbhce | sudo tee docker-compose.yml

#Starting Bloodhound
sudo docker-compose pull && docker-compose up

#The install may look like it just hangs, but it's actually running on:
# http://127.0.0.1:8080
#In the output of a fresh install you should see your temporary password 
#"Initial Password Set: " for username, use admin 
#When you access the local instance you can then change your password and use Bloodhound


Running in the future:
Run in detach mode with -d (which runs the container/containers in the background to free up your command line):


Copy
#cd into /opt/Bloodhound
sudo docker-compose up -d
#Or specify your compose file
sudo docker-compose -f docker-compose.yml up -d
To stop all containers:


Copy
sudo docker-compose -f /opt/Bloodhound/docker-compose.yml down
Credit to the video resource from InfoSec Pat here: https://www.youtube.com/watch?v=NFfHUYAyGN8

On a fresh Kali, I found this writeup by breachar really helpful: https://breachar.medium.com/install-bloodhound-ce-under-kali-linux-2024-4-2a68feebdb62
