AI Prompt Log

1) Prompt:  
   How to implement offline-first sync queue in Flutter with Firebase?  

   Key response summary:  
   Suggested using local database, maintaining a queue for offline actions, and syncing when internet is available.  

   Decision: Accepted  

   Why:  
   Helped define the overall architecture and flow of the app.  

2) Prompt (Iteration):  
   How to store offline actions safely and sync later?  

   Key response summary:  
   Use a queue with status (pending/failed) and retry mechanism.  

   Decision: Modified  

   Why:  
   Implemented using SQLite for persistence and added manual + automatic sync handling.  

3) Prompt:  
   Hive vs SQLite for this use case?  

   Key response summary:  
   Suggested both, Hive being simpler.  

   Decision: Rejected  

   Why:  
   Chose SQLite for better structured queries and easier queue management.  

4) Prompt:  
   Why are duplicate notes created after sync?  

   Key response summary:  
   Issue caused by changing IDs during retry.  

   Decision: Accepted  

   Why:  
   Fixed by using consistent document ID which solved duplication.  

5) Prompt:  
   Fix FormatException while decoding queue data  

   Key response summary:  
   Use proper JSON encoding instead of toString().  

   Decision: Accepted  

   Why:  
   This was a critical bug and got resolved using jsonEncode/jsonDecode.  

6) Prompt:  
   How to handle retry logic?  

   Key response summary:  
   Retry failed actions with delay or backoff.  

   Decision: Modified  

   Why:  
   Implemented simple one-time retry due to time constraints.  

7) Prompt:  
   How to handle conflicts?  

   Key response summary:  
   Suggested Last Write Wins or merge strategy.  

   Decision: Accepted  

   Why:  
   Used Last Write Wins as it is simple and sufficient for this use case.   

8) Prompt:  
   How to maintain correct order of notes?  

   Key response summary:  
   Sort using timestamp.  

   Decision: Accepted  

   Why:  
   Used timestamp-based ID sorting to keep latest notes on top.  